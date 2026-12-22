import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/network/base_response.dart';
import 'package:bhavapp/core/network/certificate_pinning.dart';
import 'package:bhavapp/core/network/etag_cache.dart';
import 'package:bhavapp/core/network/network_logger.dart';
import 'package:bhavapp/core/network/network_metrics.dart';
import 'package:bhavapp/core/network/offline_mutation_queue.dart';
import 'package:bhavapp/core/network/response_cache.dart';
import 'package:bhavapp/core/network/response_parser.dart';
import 'package:bhavapp/core/network/token_manager.dart';
import 'package:bhavapp/core/services/connectivity_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

/// HTTP client for one backend (one base URL).
///
/// Security and resilience, in the order a request passes through them:
/// 1. Endpoint and base URL must be configured, otherwise a clear failure.
/// 2. Offline check. Mutations are queued encrypted and replayed later.
/// 3. GET de-duplication, TTL cache and ETag revalidation.
/// 4. Bearer token from [TokenManager] (never on public endpoints).
/// 5. Certificate pinning (release builds, pinned hosts only).
/// 6. On 401: one shared token refresh, then one retry. If the refresh fails
///    the user is logged out.
/// 7. One retry for GET on timeout or 5xx.
/// 8. Logs have tokens, OTP and phone masked.
class NetworkClientManager {
  static final Map<String, Dio> _dioInstances = {};
  static final Map<String, Future<BaseResponse?>> _inFlightRequests = {};

  late final Dio _dio;
  final String baseUrl;

  /// Test seam. When set, it is attached to every new Dio and pinning is
  /// skipped (a mock adapter performs no TLS handshake).
  @visibleForTesting
  static HttpClientAdapter? testAdapter;

  @visibleForTesting
  static void resetForTesting() {
    _dioInstances.clear();
    _inFlightRequests.clear();
    testAdapter = null;
  }

  CancelToken? _cancelToken;

  /// Cancels every in-flight request made with this client.
  void cancelRequests([String reason = 'Cancelled by user']) {
    _cancelToken?.cancel(reason);
    _cancelToken = null;
  }

  CancelToken get _token => _cancelToken ??= CancelToken();

  NetworkClientManager({required this.baseUrl}) {
    _dio = _dioInstances.putIfAbsent(baseUrl, () {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      if (testAdapter != null) {
        dio.httpClientAdapter = testAdapter!;
      } else {
        CertificatePinning.apply(dio);
      }
      _addInterceptors(dio);
      return dio;
    });
  }

  // ── Interceptors ─────────────────────────────────────────────────────────

  static void _addInterceptors(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          NetworkLogger.logRequest(
            options.method,
            options.uri.toString(),
            body: options.data,
            queryParams: options.queryParameters,
            headers: options.headers.cast<String, dynamic>(),
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          NetworkLogger.logResponse(
            response.statusCode ?? 0,
            response.requestOptions.uri.toString(),
            responseBody: response.data,
          );
          handler.next(response);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final opts = error.requestOptions;
            final isPublic = opts.extra['isPublic'] == true;
            final alreadyRetried = opts.extra['authRetried'] == true;

            // Public endpoints (login, OTP, refresh): a 401 means wrong
            // credentials. Do not refresh or log out.
            // A retried request that still gets 401: give up, do not loop.
            if (!isPublic && !alreadyRetried) {
              final tokenManager = TokenManager();
              final newToken = await tokenManager.tryRefreshToken();
              if (newToken != null) {
                try {
                  opts.extra['authRetried'] = true;
                  opts.headers['Authorization'] = 'Bearer $newToken';
                  final retry = await dio.fetch(opts);
                  return handler.resolve(retry);
                } on DioException catch (e) {
                  return handler.next(e);
                }
              }
              await tokenManager.forceLogout();
            }
          }
          NetworkLogger.logError(
            error.message ?? 'Unknown error',
            error.requestOptions.uri.toString(),
            errorBody: error.response?.data,
          );
          handler.next(error);
        },
      ),
    );
  }

  // ── Public API ───────────────────────────────────────────────────────────

  /// Sends [config] with an optional typed [model] and `{id}` [pathParam].
  Future<BaseResponse<T>?> request<T>(
    ApiInput config, {
    BaseRequestModel? model,
    String? pathParam,
  }) async {
    if (!config.isConfigured) {
      return _failure<T>(
        'This feature is not available yet. Please try again later.',
        code: 'not_configured',
      );
    }

    if (_isOffline) {
      // Never queue login/OTP calls: a stale OTP replay would be wrong and
      // unsafe. Only data mutations are queued.
      final queueable =
          config.requestType != RequestType.get &&
          !config.isPublic &&
          config != ApiInput.logout;
      if (queueable) {
        await OfflineMutationQueue().enqueue(
          apiInput: config,
          model: model,
          pathParam: pathParam,
        );
        return _failure<T>(
          'No internet connection. Your request will be sent when you are back online.',
          code: 'queued_offline',
        );
      }
      return _failure<T>('No internet connection.', code: 'offline');
    }

    // GET requests: share one in-flight call between identical requests.
    if (config.requestType == RequestType.get) {
      final key = _dedupeKey(config, model, pathParam);
      final existing = _inFlightRequests[key];
      if (existing != null) return (await existing) as BaseResponse<T>?;

      final future = _execute<T>(config, model, pathParam);
      _inFlightRequests[key] = future;
      try {
        return await future;
      } finally {
        _inFlightRequests.remove(key);
      }
    }

    return _execute<T>(config, model, pathParam);
  }

  /// Uploads one file as multipart form data.
  Future<BaseResponse<T>?> uploadFile<T>({
    required ApiInput config,
    required String fileKey,
    required String filePath,
    String? fileName,
    Map<String, String>? extraFields,
    void Function(double progress)? onProgress,
  }) async {
    if (!config.isConfigured) {
      return _failure<T>(
        'This feature is not available yet.',
        code: 'not_configured',
      );
    }
    if (_isOffline) {
      return _failure<T>('No internet connection.', code: 'offline');
    }

    try {
      final file = await MultipartFile.fromFile(
        filePath,
        filename: fileName ?? filePath.split(Platform.pathSeparator).last,
      );
      final form = FormData.fromMap({fileKey: file, ...?extraFields});
      final auth = await config.headers;
      final response = await _dio.request(
        config.url(baseUrl),
        data: form,
        options: Options(
          method: 'POST',
          headers: {...auth, 'Content-Type': 'multipart/form-data'},
          extra: {'isPublic': config.isPublic},
        ),
        cancelToken: _token,
        onSendProgress:
            onProgress == null
                ? null
                : (sent, total) {
                  if (total > 0) onProgress(sent / total);
                },
      );
      return _handleResponse<T>(response, config);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  // ── Internals ────────────────────────────────────────────────────────────

  bool get _isOffline {
    if (!Get.isRegistered<ConnectivityService>()) return false;
    return Get.find<ConnectivityService>().isOffline.value;
  }

  static String _dedupeKey(ApiInput c, BaseRequestModel? m, String? p) =>
      '${c.name}|${p ?? ''}|${m != null ? jsonEncode(m.toCleanMap()) : ''}';

  Future<BaseResponse<T>?> _execute<T>(
    ApiInput config,
    BaseRequestModel? model,
    String? pathParam,
  ) async {
    try {
      return await _perform<T>(config, model, pathParam);
    } on DioException catch (e) {
      final retryable =
          config.requestType == RequestType.get &&
          (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              (e.response?.statusCode ?? 0) >= 500);
      if (retryable) {
        try {
          await Future.delayed(const Duration(milliseconds: 500));
          return await _perform<T>(config, model, pathParam);
        } on DioException catch (retryError) {
          return _handleError<T>(retryError);
        }
      }
      return _handleError<T>(e);
    }
  }

  Future<BaseResponse<T>?> _perform<T>(
    ApiInput config,
    BaseRequestModel? model,
    String? pathParam,
  ) async {
    final url =
        pathParam != null
            ? config.urlWithParam(baseUrl, pathParam)
            : config.url(baseUrl);
    final query = config.query(model);
    final body = config.body(model);
    final metrics = NetworkMetrics();
    final name = config.name;
    final isGet = config.requestType == RequestType.get;
    final cacheKey = ResponseCache.buildKey(url, query);

    if (isGet) {
      final cached = ResponseCache().get(cacheKey);
      if (cached != null) {
        metrics.recordCacheHit(name);
        return _handleResponse<T>(
          Response(
            requestOptions: RequestOptions(path: url),
            data: cached,
            statusCode: 200,
          ),
          config,
        );
      }
      metrics.recordCacheMiss(name);
    }

    final headers = await config.headers;
    if (isGet) {
      final etag = ETagCache().getETag(cacheKey);
      if (etag != null) headers['If-None-Match'] = etag;
    }

    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.request(
        url,
        data: body,
        queryParameters: query,
        options: Options(
          method: config.requestType.name.toUpperCase(),
          headers: headers,
          contentType:
              config.isFormUrlEncoded
                  ? Headers.formUrlEncodedContentType
                  : null,
          receiveTimeout: config.requestTimeout,
          sendTimeout: config.requestTimeout,
          extra: {'isPublic': config.isPublic},
          // 304 is handled below, not thrown.
          validateStatus: (s) => s != null && (s < 400 || s == 304),
        ),
        cancelToken: _token,
      );
      stopwatch.stop();

      if (response.statusCode == 304 && isGet) {
        final cachedBody = ETagCache().getBody(cacheKey);
        if (cachedBody != null) {
          metrics.recordCacheHit(name);
          metrics.recordSuccess(name, stopwatch.elapsed);
          return _handleResponse<T>(
            Response(
              requestOptions: RequestOptions(path: url),
              data: cachedBody,
              statusCode: 200,
            ),
            config,
          );
        }
      }

      final result = _handleResponse<T>(response, config);
      if (result?.isSuccess == true) {
        metrics.recordSuccess(name, stopwatch.elapsed);
      } else {
        metrics.recordError(
          name,
          stopwatch.elapsed,
          statusCode: response.statusCode,
        );
      }

      final ok = response.statusCode == 200 || response.statusCode == 201;
      if (isGet &&
          ok &&
          result?.isSuccess == true &&
          response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        ResponseCache().put(
          cacheKey,
          data,
          ttl: config.cacheTtl,
          group: config.cacheGroup,
        );
        final etag = response.headers.value('etag');
        if (etag != null && etag.isNotEmpty) {
          ETagCache().put(cacheKey, etag, data);
        }
      }

      if (!isGet && ok && result?.isSuccess == true) {
        final groups = config.invalidatesGroups;
        if (groups.isNotEmpty) ResponseCache().invalidateGroups(groups);
      }
      return result;
    } on DioException catch (e) {
      stopwatch.stop();
      metrics.recordError(
        name,
        stopwatch.elapsed,
        statusCode: e.response?.statusCode,
      );
      rethrow;
    }
  }

  /// True when [json] carries any envelope field (status, message or data).
  static bool _hasEnvelope(Map<String, dynamic> json) => [
    ...ApiEnvelope.successFlagKeys,
    ...ApiEnvelope.statusKeys,
    ...ApiEnvelope.dataKeys,
  ].any(json.containsKey);

  BaseResponse<T>? _handleResponse<T>(Response response, ApiInput config) {
    final status = response.statusCode;
    final okStatus = status == 200 || status == 201;
    final body = response.data;

    // Empty success (for example 204) or HTML/text body.
    if (body == null || body is String) {
      return BaseResponse<T>(
        success: okStatus || status == 204,
        errorDescription:
            okStatus || status == 204
                ? null
                : (body is String && body.isNotEmpty
                    ? 'Unexpected response format'
                    : null),
        statusCode: status,
      );
    }

    // A bare list at the top level is the payload itself.
    if (body is List) {
      return _parsed<T>(config, body, <String, dynamic>{}, status);
    }
    if (body is! Map<String, dynamic>) {
      return BaseResponse<T>(
        success: false,
        errorDescription: 'Unexpected response format',
        statusCode: status,
      );
    }

    if (!okStatus) {
      return BaseResponse<T>.fromJson(body, null, statusCode: status);
    }

    // HTTP 200 with an envelope that reports failure.
    if (_hasEnvelope(body) && !BaseResponse.envelopeSuccess(body)) {
      return BaseResponse<T>.fromJson(body, null, statusCode: status);
    }

    final payload =
        TaskParserRegistry.usesFullBody(config)
            ? body
            : (_hasEnvelope(body) ? BaseResponse.envelopeData(body) : body);
    return _parsed<T>(config, payload, body, status);
  }

  BaseResponse<T> _parsed<T>(
    ApiInput config,
    dynamic payload,
    Map<String, dynamic> rawBody,
    int? status,
  ) {
    final result = TaskParserRegistry.parse<T>(config, payload);
    if (result.isSuccess) {
      return BaseResponse<T>.fromParsedData(
        result.data as T,
        rawBody,
        statusCode: status,
      );
    }
    return BaseResponse<T>(
      success: false,
      errorDescription: 'Could not read the server response.',
      error: result.error,
      statusCode: status,
    );
  }

  BaseResponse<T> _failure<T>(String message, {String? code}) =>
      BaseResponse<T>(
        success: false,
        errorDescription: message,
        error: code ?? message,
      );

  BaseResponse<T>? _handleError<T>(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      return BaseResponse<T>.fromJson(
        data,
        null,
        statusCode: e.response?.statusCode,
      );
    }

    final code = e.response?.statusCode;
    final String message;
    if (code != null) {
      message = switch (code) {
        400 => 'Invalid request. Please check your input.',
        401 => 'Your session has expired. Please log in again.',
        403 => "Access denied. You don't have permission.",
        404 => 'Resource not found.',
        429 => 'Too many requests. Please try again later.',
        503 => 'Service temporarily unavailable. Please try later.',
        >= 500 => 'Server error. Please try again later.',
        _ => 'Request failed ($code).',
      };
    } else {
      message = switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          'Connection timeout. Please check your internet.',
        DioExceptionType.connectionError => 'No internet connection.',
        DioExceptionType.cancel => 'Request cancelled.',
        _ => 'An unexpected error occurred.',
      };
    }
    return BaseResponse<T>(
      success: false,
      errorDescription: message,
      error: message,
      statusCode: code,
    );
  }

  /// Replays queued offline mutations through this layer. Call once at startup.
  static void registerOfflineReplay() {
    OfflineMutationQueue().onReplay = (mutation) async {
      final input = OfflineMutationQueue.resolveApiInput(mutation.apiInputName);
      if (input == null) return true; // unknown endpoint: drop it
      final model =
          mutation.modelJson != null
              ? RawBodyRequestModel(
                Map<String, dynamic>.from(
                  jsonDecode(mutation.modelJson!) as Map,
                ),
              )
              : null;
      final client = NetworkClientManager(baseUrl: input.server.baseUrl);
      final res = await client.request<dynamic>(
        input,
        model: model,
        pathParam: mutation.pathParam,
      );
      return res?.isSuccess ?? false;
    };
  }
}
