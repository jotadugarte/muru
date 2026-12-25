import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

List<int> _heicBytes() => const [
      0x00,
      0x00,
      0x00,
      0x18,
      0x66,
      0x74,
      0x79,
      0x70,
      0x68,
      0x65,
      0x69,
      0x63,
    ];

class _FailDownloadApi extends FakeHouseholdFileApi {
  var failDownload = false;

  @override
  Future<List<int>> download(DocumentId id) async {
    if (failDownload) throw StateError('download_failed');
    return super.download(id);
  }
}

PrimerProductoController _primer({
  required CimientosRepository repo,
  required LocalDocumentStore store,
  required HouseholdFileMobileClient files,
}) {
  return PrimerProductoController(
    repo: repo,
    calendarPush: ExternalCalendarPushService(
      google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
      apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
    ),
    documentStore: store,
    householdFiles: MobileHouseholdScreenFiles(files),
  );
}

void main() {
  test('[REQ-DOC-005] a failed previous-photo delete does not drop the existing photo first',
      () async {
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
    final primer = _primer(
      repo: CimientosRepository(db),
      store: store,
      files: files,
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    expect(api.remote, hasLength(1));
    final firstId = api.remote.keys.single;
    api.failNextUpload = true;
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId), isTrue);
    expect(api.remote, hasLength(1));
  });

  test('[REQ-DOC-005] saving the rest of the profile keeps the household photo', () async {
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
    final primer = _primer(repo: repo, store: store, files: files);
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    final saved = await repo.getPetProfile(PetId('pet-pp'));
    expect(saved, isNotNull);
    final photo = saved!.photo.path;
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    final again = await repo.getPetProfile(PetId('pet-pp'));
    expect(again!.photo.path, photo);
  });

  test('[REQ-DOC-005] profile photo metadata does not persist a /photos/ path', () async {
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
    final primer = _primer(repo: repo, store: store, files: files);
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    final docs = await repo.documentsFor(PetId('pet-pp'));
    expect(docs, isNotEmpty);
    expect(docs.single.path.value.startsWith('/photos/'), isFalse);
  });

  test('[REQ-INC-002] incident photo metadata stores the uploaded byte length', () async {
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
    final controller = IncidentsController(
      repo: repo,
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 3),
      actor: ParticipantId('p-inc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    controller.toggleAdvanced();
    await controller.attachPhoto();
    await controller.quickSave();
    final docs = await repo.documentsFor(PetId('pet-inc'));
    expect(docs, isNotEmpty);
    expect(docs.single.size.value, isNot(1));
    expect(docs.single.size.value, greaterThan(1));
  });

  test('[REQ-DOC-006] open downloads the stored JPG instead of returning cached HEIC',
      () async {
    final api = _FailDownloadApi()..failDownload = true;
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    const jpeg = [0xFF, 0xD8, 0xFF, 0xD9];
    await files.add(
      id: DocumentId('heic-open'),
      petId: PetId('pet1'),
      mimeType: MimeType.heic,
      bytes: _heicBytes(),
      kind: LocalDocKind.petDocument,
    );
    api.remote['heic-open'] = jpeg;
    api.failDownload = false;
    final opened = await MobileHouseholdScreenFiles(files).openDocument(
      id: DocumentId('heic-open'),
      petId: PetId('pet1'),
      mimeType: MimeType.jpeg,
      kind: LocalDocKind.petDocument,
    );
    expect(opened, jpeg);
  });
}
