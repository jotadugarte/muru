import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/http_household_file_api.dart';

class _StatusClient extends http.BaseClient {
  _StatusClient(this.status);
  final int status;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{"error":"x"}')),
      status,
    );
  }
}

/// REQ-DOC-005 — permanent upload rejects and delete 404
void main() {
  test('[REQ-DOC-005] HTTP upload 403 is a permanent reject, not a retryable failure',
      () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      client: _StatusClient(403),
    );
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await files.add(
      id: DocumentId('forbidden-up'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(files.pendingUploads, isEmpty);
    expect(files.warning, isNotNull);
  });

  test('[REQ-DOC-005] HTTP delete 404 drops the local copy', () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      client: _StatusClient(200),
    );
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await files.add(
      id: DocumentId('gone-http'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final gone = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      client: _StatusClient(404),
    );
    final deleting = HouseholdFileMobileClient(
      api: gone,
      store: store,
      upload: files.upload,
    );
    deleting.rememberLocalBytes(DocumentId('gone-http'), const [1, 2, 3, 4]);
    await deleting.delete(DocumentId('gone-http'));
    expect(deleting.localBytes(DocumentId('gone-http')), isNull);
    expect(deleting.warning, isNull);
  });
}
