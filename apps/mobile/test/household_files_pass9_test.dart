import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

void main() {
  test('[REQ-DOC-005] refresh does not restore a file whose delete is still pending', () async {
    final api = FakeHouseholdFileApi();
    final client = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('d-keep-deleted'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    api.failNextDelete = true;
    await client.delete(DocumentId('d-keep-deleted'));
    api.failNextDelete = true;
    await client.refreshListed();
    expect(client.localBytes(DocumentId('d-keep-deleted')), isNull);
    expect(client.pendingDeletes, contains('d-keep-deleted'));
  });

  test('[REQ-DOC-005] leftover rejected upload does not throw', () async {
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
        id: DocumentId('left-reject'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/left.pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    client.rememberLocalBytes(DocumentId('left-reject'), const [1, 2, 3, 4]);
    api.rejectNextUpload = true;
    await client.uploadLeftovers();
    expect(client.localBytes(DocumentId('left-reject')), isNotNull);
  });

  test('[REQ-DOC-005] pending upload still saves document metadata', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi()..failNextUpload = true;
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
    expect(primer.lastDocId, isNotNull);
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs.any((d) => d.id == primer.lastDocId), isTrue);
  });

  test('[REQ-DOC-005] pending delete keeps document metadata until the server accepts', () async {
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
    api.failNextDelete = true;
    await primer.deleteHouseholdFile();
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs.any((d) => d.id == id), isTrue);
  });

  test('[REQ-PET-003] archived Primer pet rejects a new household file', () async {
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
    await repo.setPetArchived(PetId('pet-pp'), archived: true);
    await primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isEmpty);
    expect(store.allLocalDocuments(), isEmpty);
  });

  test('[REQ-SAL-005] lab PDF attaches and delete marks the attachment missing', () async {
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
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    await controller.addLab();
    final lab = controller.labs.forPet(PetId('pet-sc')).single;
    expect(lab.attachmentId, isNotNull);
    await controller.deleteHealthDoc();
    final after = controller.labs.forPet(PetId('pet-sc')).single;
    expect(after.attachmentMissing, isTrue);
    expect(controller.status, contains('missing'));
  });
}
