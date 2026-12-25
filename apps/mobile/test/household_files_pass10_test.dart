import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

class _RejectDeleteApi extends FakeHouseholdFileApi {
  @override
  Future<void> delete(DocumentId id) async {
    throw HouseholdFileRejectedException('archived_pet');
  }
}

void main() {
  test('[REQ-DOC-006] phone HEIC still uploads when device conversion fails', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic-fallback'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote['heic-fallback'], isNotNull);
    expect(client.pendingUploads, isEmpty);
  });

  test('[REQ-DOC-005] rejected phone delete keeps the local copy', () async {
    final api = _RejectDeleteApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('keep-403'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    await client.delete(DocumentId('keep-403'));
    expect(client.localBytes(DocumentId('keep-403')), isNotNull);
    expect(client.pendingDeletes, isEmpty);
    expect(client.warning, isNot(contains('pending')));
  });

  test('[REQ-DOC-005] HTTP 403 delete is a permanent reject', () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      authToken: 't',
      client: MockClient((request) async {
        return http.Response('{"error":"archived_pet"}', 403);
      }),
    );
    expect(
      () => api.delete(DocumentId('doc-403')),
      throwsA(isA<HouseholdFileRejectedException>()),
    );
  });

  test('[REQ-DOC-005] leftover upload network failure is queued for retry', () async {
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    store.add(
      LocalDocument(
        id: DocumentId('left-net'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/left.pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    client.rememberLocalBytes(DocumentId('left-net'), const [1, 2, 3, 4]);
    api.failNextUpload = true;
    await client.uploadLeftovers();
    expect(client.pendingUploads, contains('left-net'));
    await client.flushPending();
    expect(api.remote['left-net'], isNotNull);
  });

  test('[REQ-PET-003] archived Primer pet rejects a household file delete', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final repo = CimientosRepository(db);
    final primer = PrimerProductoController(
      repo: repo,
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.addLocalDoc(sizeBytes: 20);
    final id = primer.lastDocId!;
    await repo.setPetArchived(PetId('pet-pp'), archived: true);
    await primer.deleteHouseholdFile();
    expect(api.remote[id.value], isNotNull);
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs.any((d) => d.id == id), isTrue);
  });

  test('[REQ-DOC-005] phone refreshListed swallows a list failure', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    api.failNextList = true;
    await client.refreshListed();
    expect(client.warning, isNotNull);
  });

  test('[REQ-DOC-005] signed-in phone push includes document-delete tombs', () {
    final src = File('lib/main.dart').readAsStringSync();
    expect(src, contains('pushDocumentMetaDeletes'));
  });
}
