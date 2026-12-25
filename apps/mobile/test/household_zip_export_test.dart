import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_zip_export.dart';

/// REQ-DOC-003 / REQ-DOC-004
void main() {
  late FakeHouseholdFileApi api;
  late HouseholdFileMobileClient files;
  late HouseholdMobileZipExporter exporter;

  setUp(() {
    api = FakeHouseholdFileApi();
    files = HouseholdFileMobileClient(
      api: api,
      store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [0xFF, 0xD8]),
      ),
    );
    exporter = HouseholdMobileZipExporter(files: files);
  });

  test('[REQ-DOC-003] phone with internet ZIP downloads missing household files', () async {
    api.remote['remote'] = const [0x25, 0x50, 0x44, 0x46];
    files.store.add(
      LocalDocument(
        id: DocumentId('remote'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/cache/remote'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    files.online = true;
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    final names = archive.files.map((f) => f.name).join(' ');
    expect(names, contains('remote'));
    expect(files.localBytes(DocumentId('remote')), const [0x25, 0x50, 0x44, 0x46]);
    expect(exporter.warning, isNull);
  });

  test('[REQ-DOC-003] offline ZIP uses local files and warns if some are missing', () async {
    files.store.add(
      LocalDocument(
        id: DocumentId('here'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/cache/here'),
        size: StorageBytes(2),
        kind: LocalDocKind.petDocument,
      ),
    );
    files.rememberLocalBytes(DocumentId('here'), const [1, 2]);
    files.store.add(
      LocalDocument(
        id: DocumentId('missing'),
        petId: PetId('luna'),
        mimeType: MimeType.jpeg,
        path: FilePath('/cache/missing'),
        size: StorageBytes(2),
        kind: LocalDocKind.petDocument,
      ),
    );
    api.remote['missing'] = const [3, 4];
    files.online = false;
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    expect(exporter.warning, isNotNull);
    expect(exporter.warning!.toLowerCase(), contains('missing'));
  });

  test('[REQ-DOC-003] phone ZIP with internet lists files uploaded on another device',
      () async {
    await api.upload(
      id: DocumentId('other-phone'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    files.online = true;
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    expect(archive.files.any((f) => f.name.contains('other-phone')), isTrue);
  });

  test('[REQ-DOC-003] per-pet ZIP uses household files when production has no local bytes',
      () async {
    await api.upload(
      id: DocumentId('pet-zip'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    files.online = true;
    final zip = await exporter.exportPet(PetId('luna'));
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    expect(archive.files.any((f) => f.name.contains('pet-zip')), isTrue);
  });
}
