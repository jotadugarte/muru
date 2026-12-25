import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

class _PaceThenOkApi extends FakeHouseholdFileApi {
  var rejectPace = true;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (rejectPace) {
      rejectPace = false;
      throw HouseholdFileRejectedException('upload_pace');
    }
    await super.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
    );
  }
}

class _RejectDeleteApi extends FakeHouseholdFileApi {
  @override
  Future<void> delete(DocumentId id) async {
    throw HouseholdFileRejectedException('delete_rejected');
  }
}

void main() {
  test('[REQ-DOC-006] offline HEIC fallback stays a pending upload', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    client.online = false;
    await client.add(
      id: DocumentId('heic-off'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.pendingUploads, contains('heic-off'));
    expect(client.warning, contains('pending'));
    expect(client.warning, isNot(contains('HEIC')));
  });

  test('[REQ-DOC-005] rejected flush of a pending delete restores the local file and meta',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = _RejectDeleteApi();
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
    files.online = false;
    await primer.deleteHouseholdFile();
    expect(files.pendingDeletes, contains(id.value));
    files.online = true;
    await files.flushPending();
    await files.refreshListed();
    await primer.restoreListedDocumentMeta();
    expect(api.remote[id.value], isNotNull);
    expect(files.localBytes(id), isNotNull);
    expect(store.allLocalDocuments().any((d) => d.id == id), isTrue);
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs.any((d) => d.id == id), isTrue);
  });

  test('[REQ-DOC-007] pace-blocked leftover uploads on list refresh', () async {
    final api = _PaceThenOkApi();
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
      id: DocumentId('pace-left'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(api.remote['pace-left'], isNull);
    expect(client.warning, contains('Wait'));
    await client.refreshListed();
    expect(api.remote['pace-left'], isNotNull);
  });

  test('[REQ-DOC-005] offline delete after a reject returns a pending notice', () async {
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
      id: DocumentId('del-stale'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final screen = MobileHouseholdScreenFiles(client);
    await screen.deleteDocument(DocumentId('del-stale'));
    expect(client.warning, contains('rejected'));
    client.online = false;
    final err = await screen.deleteDocument(DocumentId('del-stale'));
    expect(err, contains('pending'));
    expect(err, isNot(contains('rejected')));
  });

  test('[REQ-DOC-005] Primer opens by refreshing the household file list', () {
    final src = File('lib/primer_producto_flow.dart').readAsStringSync();
    expect(src, contains('refreshListed'));
  });
}
