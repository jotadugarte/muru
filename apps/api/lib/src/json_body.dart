import 'package:dart_frog/dart_frog.dart';

/// Stable 400 key when the body is missing, not JSON, or not an object.
/// REQ-AUTH-002 / REQ-AUTH-003 / REQ-INV-001
const String invalidJsonError = 'invalid_json';

/// Stable 400 key when a JSON field has the wrong type.
/// REQ-AUTH-002 / REQ-AUTH-003 / REQ-INV-001
const String invalidBodyError = 'invalid_body';

/// Reads a JSON object. Null means missing, not JSON, or not an object.
/// REQ-AUTH-002
Future<Map<String, Object?>?> readJsonObject(Request request) async {
  assert(
    request.method == HttpMethod.post || request.method == HttpMethod.put,
    'pre: JSON body is read on POST or PUT',
  );
  try {
    final decoded = await request.json();
    if (decoded is! Map) {
      return null;
    }
    final body = Map<String, Object?>.from(decoded);
    assert(body.length == decoded.length, 'post: decoded JSON object');
    return body;
  } on Object {
    return null;
  }
}

/// True when [key] is present and is not a String. REQ-AUTH-002
bool jsonFieldHasWrongStringType(Map<String, Object?> body, String key) {
  assert(key.isNotEmpty, 'pre: field name');
  if (!body.containsKey(key) || body[key] == null) {
    return false;
  }
  return body[key] is! String;
}

/// Reads an optional string after [jsonFieldHasWrongStringType] was checked.
/// REQ-AUTH-002
String? jsonOptionalString(Map<String, Object?> body, String key) {
  assert(key.isNotEmpty, 'pre: field name');
  final value = body[key];
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  return null;
}

/// HTTP 400 JSON body with a stable error key. REQ-AUTH-002
Response jsonBadRequest(String error) {
  assert(error.isNotEmpty, 'pre: error key');
  return Response.json(statusCode: 400, body: {'error': error});
}
