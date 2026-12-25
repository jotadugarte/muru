import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/household_zip_export.dart';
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

void main() {
  test('[REQ-DOC-006] offline ZIP does not pack HEIC fallback bytes as a JPG', () async {
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: FakeHouseholdFileApi(),
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    files.online = false;
    await files.add(
      id: DocumentId('heic-zip'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: _heicBytes(),
      kind: LocalDocKind.petDocument,
    );
    store.add(
      LocalDocument(
        id: DocumentId('keep-pdf'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/cache/keep-pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    files.rememberLocalBytes(DocumentId('keep-pdf'), const [0x25, 0x50, 0x44, 0x46]);
    final zip = await HouseholdMobileZipExporter(files: files).exportHousehold();
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    for (final file in archive.files) {
      if (file.name == 'manifest.json') continue;
      final bytes = file.content as List<int>;
      expect(bytes.length >= 8 && bytes[4] == 0x66 && bytes[5] == 0x74, isFalse);
    }
  });

  test('[REQ-DOC-005] saving a profile photo uploads a household file', () async {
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
    final primer = PrimerProductoController(
      repo: CimientosRepository(db),
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: store,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await primer.saveFullProfile(name: 'Luna', species: 'cat');
    await primer.saveProfilePhoto();
    expect(api.remote, isNotEmpty);
    expect(api.remoteKinds.values, contains(LocalDocKind.profilePhoto));
    final firstId = api.remote.keys.single;
    await primer.saveProfilePhoto();
    expect(api.remote.containsKey(firstId), isFalse);
    expect(api.remote, hasLength(1));
  });

  test('[REQ-DOC-005] Primer add saves the new document meta, not a listed placeholder',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    store.rememberStored(
      LocalDocument(
        id: DocumentId('listed-old'),
        petId: PetId('pet-pp'),
        mimeType: MimeType.pdf,
        path: FilePath('/listed/listed-old'),
        size: StorageBytes(1),
        kind: LocalDocKind.petDocument,
      ),
    );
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
    final saved = await repo.documentsFor(PetId('pet-pp'));
    final added = saved.singleWhere((doc) => doc.id == primer.lastDocId);
    expect(added.size.value, 20);
  });
}
