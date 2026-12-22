import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:muru_domain/muru_domain.dart';

import 'household_file_sync.dart';

/// HTTPS household file upload/download/delete. REQ-DOC-005
class HttpHouseholdFileApi implements HouseholdFileApi {
  HttpHouseholdFileApi({
    required this.baseUrl,
    this.authToken,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? authToken;
  final http.Client _client;

  Uri _uri(String path) {
    final root =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root$path');
  }

  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
  }) async {
    assert(bytes.isNotEmpty, 'pre: bytes');
    final response = await _client.post(
      _uri('/household/files'),
      headers: _headers,
      body: jsonEncode({
        'documentId': id.value,
        'petId': petId?.value ?? 'unknown',
        'mimeType': mimeType.name,
        'bytesBase64': base64Encode(bytes),
      }),
    );
    if (response.statusCode != 200) {
      throw StateError('upload_failed');
    }
  }

  @override
  Future<List<int>> download(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final response = await _client.get(
      _uri('/household/files/${id.value}'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw StateError('missing');
    }
    assert(response.bodyBytes.isNotEmpty, 'post: bytes');
    return response.bodyBytes;
  }

  @override
  Future<void> delete(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final response = await _client.delete(
      _uri('/household/files/${id.value}'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw StateError('delete_failed');
    }
  }

  @override
  Future<bool> exists(DocumentId id) async {
    try {
      await download(id);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<HouseholdFileListing>> list() async {
    final response = await _client.get(
      _uri('/household/files'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw StateError('list_failed');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final raw = body['files'] as List<dynamic>? ?? const [];
    final out = <HouseholdFileListing>[];
    const max = 100000;
    var n = 0;
    for (final item in raw) {
      assert(n < max, 'pre: bounded');
      n++;
      final row = Map<String, dynamic>.from(item as Map);
      out.add(
        HouseholdFileListing(
          id: DocumentId('${row['documentId'] ?? ''}'),
          petId: PetId('${row['petId'] ?? 'unknown'}'),
          mimeType: MimeType.fromWire('${row['mimeType'] ?? 'pdf'}'),
        ),
      );
    }
    return out;
  }
}
