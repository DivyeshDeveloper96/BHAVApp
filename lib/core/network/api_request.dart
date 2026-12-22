//Request type is defined in this file, and the request body is
enum RequestType { get, put, delete, patch, post }

enum ParameterEncoding { urlEncoded, json, urlJson }

abstract class BaseRequestModel {
  const BaseRequestModel();

  /// Convert request object into API-ready map payload.
  Map<String, dynamic> toMap();

  /// Optional: remove null values before sending to API.
  Map<String, dynamic> toCleanMap() {
    final map = toMap();
    map.removeWhere((key, value) => value == null);
    return map;
  }
}

/// A request model that wraps a pre-serialized JSON map.
/// Used by [OfflineMutationQueue] to replay queued mutations with their
/// original request body without needing the original typed model class.
class RawBodyRequestModel extends BaseRequestModel {
  final Map<String, dynamic> _body;

  const RawBodyRequestModel(this._body);

  @override
  Map<String, dynamic> toMap() => _body;
}
