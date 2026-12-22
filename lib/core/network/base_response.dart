import 'package:bhavapp/core/network/pagination.dart';

/// Names of the envelope fields the BHAVApp backend uses.
///
/// This is the single place to adapt to the real response shape. The parser
/// accepts every listed alias, so a backend that returns
/// `{ "success": true, "message": "...", "data": {...} }` or
/// `{ "ResponseStatus": "Success", "ResponseMessage": "...", "Data": {...} }`
/// both work. Tighten these lists once the API contract is confirmed.
class ApiEnvelope {
  const ApiEnvelope._();

  /// Boolean success flag keys.
  static const successFlagKeys = ['success', 'isSuccess'];

  /// String status keys. Compared case-insensitively against [successValues].
  static const statusKeys = ['ResponseStatus', 'Status', 'status'];
  static const successValues = ['success', 'ok', 'succeeded'];

  static const messageKeys = [
    'ResponseMessage',
    'message',
    'Message',
    'errorDescription',
    'error_description',
    'error',
  ];

  static const dataKeys = ['Data', 'data'];
}

class BaseResponse<T> {
  final bool success;
  final String? errorDescription;
  final T? data;
  final String? error;
  final int? statusCode;
  final PaginationMeta? pagination;

  BaseResponse({
    required this.success,
    this.errorDescription,
    this.data,
    this.error,
    this.statusCode,
    this.pagination,
  });

  /// Reads the first non-null value among [keys].
  static dynamic _first(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      if (json[k] != null) return json[k];
    }
    return null;
  }

  /// Whether the envelope in [json] reports success.
  static bool envelopeSuccess(Map<String, dynamic> json) {
    final flag = _first(json, ApiEnvelope.successFlagKeys);
    if (flag is bool) return flag;
    final status = _first(json, ApiEnvelope.statusKeys);
    if (status != null) {
      return ApiEnvelope.successValues.contains(
        status.toString().toLowerCase(),
      );
    }
    return json.containsKey('Data') || json.containsKey('data');
  }

  /// Human readable message from [json], or null.
  static String? envelopeMessage(Map<String, dynamic> json) {
    final raw = _first(json, ApiEnvelope.messageKeys);
    if (raw is String) return raw;
    if (raw is Map && raw['message'] is String) return raw['message'] as String;
    return raw?.toString();
  }

  static dynamic envelopeData(Map<String, dynamic> json) =>
      _first(json, ApiEnvelope.dataKeys);

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? parseData, {
    PaginationMeta? pagination,
    int? statusCode,
  }) {
    final isSuccess = envelopeSuccess(json);
    final message = envelopeMessage(json);
    final rawData = envelopeData(json);

    PaginationMeta? paginationMeta = pagination;
    final meta = json['meta'];
    if (paginationMeta == null && meta is Map<String, dynamic>) {
      final p = meta['pagination'];
      if (p is Map<String, dynamic>) {
        paginationMeta = PaginationMeta.fromJson(p);
      }
    }

    return BaseResponse<T>(
      success: isSuccess,
      errorDescription: isSuccess ? null : (message ?? 'Something went wrong.'),
      error: isSuccess ? null : (message ?? 'error'),
      data:
          isSuccess && parseData != null && rawData != null
              ? parseData(rawData)
              : null,
      statusCode: statusCode,
      pagination: paginationMeta,
    );
  }

  /// Builds a successful response from data that a task-specific parser
  /// already parsed. It does not re-derive success from the envelope.
  factory BaseResponse.fromParsedData(
    T data,
    Map<String, dynamic> rawJson, {
    int? statusCode,
  }) {
    PaginationMeta? paginationMeta;
    final meta = rawJson['meta'];
    if (meta is Map<String, dynamic>) {
      final p = meta['pagination'];
      if (p is Map<String, dynamic>) {
        paginationMeta = PaginationMeta.fromJson(p);
      }
    }
    return BaseResponse<T>(
      success: true,
      data: data,
      statusCode: statusCode,
      pagination: paginationMeta,
    );
  }

  bool get isSuccess => success;

  /// Message to show the user.
  String get message => errorDescription ?? error ?? '';

  bool get hasMore => pagination?.hasMore ?? false;
  int get nextPage => pagination?.nextPage ?? 1;
  int get totalItems => pagination?.total ?? 0;
}
