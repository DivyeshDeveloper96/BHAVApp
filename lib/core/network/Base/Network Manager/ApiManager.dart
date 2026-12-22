import 'dart:io';

import 'package:bhavapp/core/network/Base/Network%20Manager/ApiRequest.dart';
import 'package:bhavapp/core/network/Base/Network%20Manager/ApiTaskCode.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../../../shared/common.dart';
import '../../../../shared/shared_pref_manager.dart';
import '../../../../shared/shared_pref_key.dart';
import 'BaseResponse.dart';
import 'ResponseParser.dart';

enum ApiType { get, put, update, delete, patch, post }

class ApiManager {
  final Dio _dio;
  static final ApiManager _instance = ApiManager._internal();

  factory ApiManager() => _instance;

  static final _cacheOptions = CacheOptions(
    store: MemCacheStore(),
    policy: CachePolicy.request,
    maxStale: const Duration(minutes: 5),
  );

  ApiManager._internal() : _dio = Dio() {
    // Connection pooling
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.maxConnectionsPerHost = 6;
      client.idleTimeout = const Duration(seconds: 15);
      return client;
    };

    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 15);

    // Cache interceptor for GET requests
    _dio.interceptors.add(DioCacheInterceptor(options: _cacheOptions));

    // Auth + logging interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Token injection
          final token = SharedPrefManager.instance.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }
          printValue("→ ${options.method} ${options.uri}");
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (response.statusCode == 401) {
            // TODO: trigger logout/refresh token flow
            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          printValue("✗ ${error.requestOptions.method} ${error.requestOptions.uri} → ${error.response?.statusCode}");
          return handler.next(error);
        },
      ),
    );

    // Retry interceptor
    _dio.interceptors.add(_RetryInterceptor(_dio));
  }

  /// Cancel token for request cancellation
  CancelToken createCancelToken() => CancelToken();

  void _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          throw Exception("Session expired. Please login again.");
        }
        throw Exception("Server error: $statusCode");
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        throw Exception("Request timed out");
      case DioExceptionType.cancel:
        throw Exception("Request cancelled");
      default:
        throw Exception("Network error");
    }
  }
}

/// Simple retry interceptor with exponential backoff for 5xx and timeouts.
class _RetryInterceptor extends Interceptor {
  final Dio _dio;
  static const _maxRetries = 2;

  _RetryInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final shouldRetry = _isRetryable(err);
    final attempt = (err.requestOptions.extra['_retryCount'] as int?) ?? 0;

    if (shouldRetry && attempt < _maxRetries) {
      await Future.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      err.requestOptions.extra['_retryCount'] = attempt + 1;
      try {
        final response = await _dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    return handler.next(err);
  }

  bool _isRetryable(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) return true;
    final code = err.response?.statusCode ?? 0;
    return code >= 500;
  }
}

extension ApiManagerExtension on ApiManager {
  Future<ApiResponse<T>?> makeRequest<T>({
    required ApiRequest request,
    required ApiTaskCode taskcode,
    CancelToken? cancelToken,
  }) async {
    try {
      Response response;
      final options = Options(headers: request.headers);

      switch (request.method) {
        case ApiType.get:
          response = await _dio.get(request.endpoint,
              queryParameters: request.query, options: options, cancelToken: cancelToken);
        case ApiType.post:
          response = await _dio.post(request.endpoint,
              data: request.body, options: options, cancelToken: cancelToken);
        case ApiType.put:
          response = await _dio.put(request.endpoint,
              data: request.body, options: options, cancelToken: cancelToken);
        case ApiType.delete:
          response = await _dio.delete(request.endpoint,
              data: request.body, options: options, cancelToken: cancelToken);
        case ApiType.patch:
          response = await _dio.patch(request.endpoint,
              data: request.body, options: options, cancelToken: cancelToken);
        default:
          throw Exception("Invalid API type");
      }

      final bodyMap = (response.data is Map<String, dynamic>)
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      final int statusCode = response.statusCode ?? 0;
      final String? responseStatus =
          (bodyMap['ResponseStatus'] ?? bodyMap['Status'])?.toString().toLowerCase();
      final bool isSuccessStatus = statusCode == 200 || statusCode == 201;
      final bool hasData = bodyMap.containsKey('Data') && bodyMap['Data'] != null;

      if (isSuccessStatus && (responseStatus == 'success' || hasData)) {
        final parsedData = TaskParserRegistry.parse<T>(taskcode, bodyMap['Data']);
        return ApiResponse<T>.fromJson(bodyMap, (_) => parsedData);
      } else {
        return ApiResponse<T>.fromJson(bodyMap, (_) => null as T);
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) return null;
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(
            e.response!.data as Map<String, dynamic>, (_) => null as T);
      }
      _handleDioError(e);
      return null;
    }
  }
}

extension UploadExtension on ApiManager {
  Future<ApiResponse<T>?> uploadRequest<T>({
    required ApiRequest request,
    required ApiTaskCode taskcode,
    required File file,
    required String filedKey,
    CancelToken? cancelToken,
  }) async {
    try {
      final body = Map<String, dynamic>.from(request.body ?? {});
      final filePath = file.path;
      final fileName = filePath.split('/').last;
      final mimeType = lookupMimeType(filePath);

      final multipartFile = await MultipartFile.fromFile(
        filePath,
        filename: fileName,
        contentType: mimeType != null ? MediaType.parse(mimeType) : null,
      );

      final formData = FormData.fromMap({...body, filedKey: multipartFile});
      request.headers?["Content-Type"] = 'multipart/form-data';

      final response = await _dio.post(
        request.endpoint,
        data: formData,
        options: Options(headers: request.headers),
        cancelToken: cancelToken,
      );

      final responseBody = response.data;
      if (response.statusCode == 200 && responseBody['Status'] == 'Success') {
        final parsedData = TaskParserRegistry.parse<T>(taskcode, responseBody['Data']);
        return ApiResponse<T>.fromJson(responseBody, (_) => parsedData);
      } else {
        return ApiResponse<T>.fromJson(responseBody, (_) => null as T);
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) return null;
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(
            e.response!.data as Map<String, dynamic>, (_) => null as T);
      }
      _handleDioError(e);
      return null;
    }
  }
}
