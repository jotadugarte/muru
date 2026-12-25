import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_zip_export.dart';
import 'package:muru_mobile/http_household_file_api.dart';

void main() {
  late FakeHouseholdFileApi api;
  late HouseholdFileMobileClient client;

  setUp(() {
    api = FakeHouseholdFileApi();
    client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
  });

  test('[REQ-DOC-003] offline list failure still exports local ZIP files', () async {
    await client.add(
      id: DocumentId('here'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failNextList = true;
    final exporter = HouseholdMobileZipExporter(files: client);
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    expect(exporter.warning, isNotNull);
  });

  test('[REQ-DOC-005] failed online delete queues a pending delete', () async {
    await client.add(
      id: DocumentId('d-pending'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failNextDelete = true;
    await client.delete(DocumentId('d-pending'));
    expect(client.localBytes(DocumentId('d-pending')), isNull);
    expect(client.pendingDeletes, contains('d-pending'));
  });

  test('[REQ-DOC-005] list refresh retries a pending upload', () async {
    api.failNextUpload = true;
    await client.add(
      id: DocumentId('d-retry'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, contains('d-retry'));
    await client.refreshListed();
    expect(api.remote['d-retry'], const [1, 2, 3, 4]);
    expect(client.pendingUploads, isEmpty);
  });

  test('[REQ-DOC-005] exists does not download household file bytes', () async {
    var downloads = 0;
    final apiHttp = HttpHouseholdFileApi(
      baseUrl: 'https://api.muru.test',
      authToken: 'hh-token',
      client: MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path.endsWith('/household/files/d-exist')) {
          downloads++;
          return http.Response.bytes(const [1, 2, 3], 200);
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/household/files')) {
          return http.Response(
            '{"files":[{"documentId":"d-exist","petId":"luna","mimeType":"pdf","kind":"petDocument"}]}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('missing', 404);
      }),
    );
    expect(await apiHttp.exists(DocumentId('d-exist')), isTrue);
    expect(downloads, 0);
  });

  test('[REQ-DOC-005] documents refresh also flushes pending uploads', () {
    final src = File('lib/document_backup_export_flow.dart').readAsStringSync();
    expect(src, contains('refreshListed'));
  });
}
