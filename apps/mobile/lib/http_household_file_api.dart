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
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    assert(bytes.isNotEmpty, 'pre: bytes');
    final pet = petId?.value.trim() ?? '';
    if (pet.isEmpty) {
      throw ArgumentError('petId required');
    }
    final response = await _client.post(
      _uri('/household/files'),
      headers: _headers,
      body: jsonEncode({
        'documentId': id.value,
        'petId': pet,
        'mimeType': mimeType.name,
        'kind': kind.name,
        'retry': retry,
        'bytesBase64': base64Encode(bytes),
      }),
    );
    if (response.statusCode == 200) {
      assert(response.statusCode == 200, 'post: uploaded');
      return;
    }
    if (response.statusCode == 429) {
      throw HouseholdFileRejectedException('upload_pace');
    }
    if (response.statusCode == 413) {
      throw HouseholdFileRejectedException('file_too_large');
    }
    if (response.statusCode == 415) {
      throw HouseholdFileRejectedException('unsupported_type');
    }
    if (response.statusCode == 422) {
      throw HouseholdFileRejectedException('heic_conversion_failed');
    }
    if (response.statusCode == 409) {
      throw HouseholdFileRejectedException('deleted');
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw HouseholdFileRejectedException('upload_rejected');
    }
    throw StateError('upload_failed');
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
    if (response.statusCode == 200 || response.statusCode == 404) {
      assert(
        response.statusCode == 200 || response.statusCode == 404,
        'post: deleted',
      );
      return;
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw HouseholdFileRejectedException('delete_rejected');
    }
    throw StateError('delete_failed');
  }

  @override
  Future<bool> exists(DocumentId id) async {
    try {
      final rows = await list();
      const max = 100000;
      var n = 0;
      for (final row in rows) {
        if (n >= max) break;
        n++;
        if (row.id == id) return true;
      }
      return false;
    } catch (_) {
      rethrow;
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
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final row = Map<String, dynamic>.from(item as Map);
      final documentId = '${row['documentId'] ?? ''}'.trim();
      final petId = '${row['petId'] ?? ''}'.trim();
      if (documentId.isEmpty || petId.isEmpty) continue;
      out.add(
        HouseholdFileListing(
          id: DocumentId(documentId),
          petId: PetId(petId),
          mimeType: MimeType.fromWire('${row['mimeType'] ?? 'pdf'}'),
          kind: localDocKindFromWire('${row['kind'] ?? 'petDocument'}'),
          sizeBytes: StorageBytes(_listedSize(row['sizeBytes'])),
        ),
      );
    }
    return out;
  }
}

int _listedSize(Object? raw) {
  if (raw is int && raw > 0) return raw;
  if (raw is num && raw > 0) return raw.toInt();
  return 1;
}
