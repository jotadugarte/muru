import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/browser_document_store.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/household_web_zip.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _ListMissingApi implements HouseholdFileApi {
  _ListMissingApi(this.inner);
  final FakeHouseholdFileApi inner;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) {
    return inner.upload(
      id: id,
      bytes: bytes,
      mimeType: mimeType,
      petId: petId,
      kind: kind,
    );
  }

  @override
  Future<List<int>> download(DocumentId id) {
    if (id.value == 'gone') throw StateError('missing');
    return inner.download(id);
  }

  @override
  Future<void> delete(DocumentId id) => inner.delete(id);

  @override
  Future<bool> exists(DocumentId id) => inner.exists(id);

  @override
  Future<List<HouseholdFileListing>> list() async {
    final rows = await inner.list();
    return [
      ...rows,
      HouseholdFileListing(
        id: DocumentId('gone'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
      ),
    ];
  }
}

/// REQ-DOC-003 / REQ-DOC-008 / REQ-WEB-001
void main() {
  test('[REQ-DOC-003] web ZIP needs internet', () async {
    final api = FakeHouseholdFileApi();
    api.remote['d1'] = const [0x25, 0x50, 0x44, 0x46];
    api.remotePets['d1'] = PetId('luna');
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    files.rememberListed(DocumentId('d1'), PetId('luna'));
    files.online = false;
    final exporter = HouseholdWebZipExporter(files: files, api: api);
    final zip = await exporter.exportHousehold();
    expect(zip, isNull);
    expect(exporter.error, isNotNull);
    expect(exporter.error!.toLowerCase(), contains('internet'));
  });

  test('[REQ-DOC-003] web ZIP with internet packs readable files', () async {
    final api = FakeHouseholdFileApi();
    api.remote['d1'] = const [0x25, 0x50, 0x44, 0x46];
    api.remotePets['d1'] = PetId('luna');
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    files.rememberListed(DocumentId('d1'), PetId('luna'));
    files.online = true;
    final exporter = HouseholdWebZipExporter(files: files, api: api);
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    expect(archive.files.any((f) => f.name.contains('d1')), isTrue);
  });

  test('[REQ-DOC-003] web ZIP packs a file uploaded on another device after reload', () async {
    final api = FakeHouseholdFileApi();
    await api.upload(
      id: DocumentId('d-phone'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    files.online = true;
    final exporter = HouseholdWebZipExporter(files: files, api: api);
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    final archive = ZipDecoder().decodeBytes(zip!);
    expect(archive.files.any((f) => f.name.contains('d-phone')), isTrue);
  });

  test('[REQ-DOC-003] web ZIP packs a stored file larger than 10 MiB', () async {
    final api = FakeHouseholdFileApi();
    final big = List<int>.filled(10 * 1024 * 1024 + 8, 1);
    big[0] = 0x25;
    await api.upload(
      id: DocumentId('big-stored'),
      bytes: big,
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    files.online = true;
    final exporter = HouseholdWebZipExporter(files: files, api: api);
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
  });

  test('[REQ-DOC-003] web ZIP skips a listed file that cannot be downloaded', () async {
    final inner = FakeHouseholdFileApi();
    await inner.upload(
      id: DocumentId('kept'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final api = _ListMissingApi(inner);
    final files = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    files.online = true;
    final exporter = HouseholdWebZipExporter(files: files, api: api);
    final zip = await exporter.exportHousehold();
    expect(zip, isNotNull);
    expect(exporter.error ?? '', isNot(contains('internet')));
    final archive = ZipDecoder().decodeBytes(zip!);
    expect(archive.files.any((f) => f.name.contains('kept')), isTrue);
  });

  test('[REQ-DOC-008] web copy says files live in Müru and are encrypted', () {
    expect(
      BrowserLocalDocumentStore.guidance.toLowerCase(),
      contains('every device'),
    );
    expect(
      BrowserLocalDocumentStore.guidance.toLowerCase(),
      contains('encrypted'),
    );
  });
}
