import 'package:archive/archive.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-003 / REQ-DOC-004 / REQ-DOC-008
void main() {
  test('[REQ-DOC-006] ZIP contains readable JPG/PDF, not HEIC', () async {
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    store.add(
      LocalDocument(
        id: DocumentId('heic-as-jpg'),
        petId: PetId('luna'),
        mimeType: MimeType.jpeg,
        path: FilePath('/cache/heic-as-jpg'),
        size: StorageBytes(4),
        kind: LocalDocKind.petDocument,
      ),
    );
    store.add(
      LocalDocument(
        id: DocumentId('pdf'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/cache/pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.health,
      ),
    );
    final pkg = ExportPackage.plan(
      store: store,
      scope: const HouseholdExportScope(),
      fileExists: (_) => true,
    );
    expect(pkg.included.map((e) => e.zipRelativePath), isNot(contains('heic')));
    final zip = DocumentZipBuilder().build(
      package: pkg,
      bytesForPath: (p) => p.value.contains('pdf')
          ? const [0x25, 0x50, 0x44, 0x46]
          : const [0xFF, 0xD8, 0xFF, 0xD9],
    );
    final archive = ZipDecoder().decodeBytes(zip);
    final names = archive.files.map((f) => f.name).toList();
    expect(names.any((n) => n.endsWith('.jpg')), isTrue);
    expect(names.any((n) => n.endsWith('.pdf')), isTrue);
    expect(names.any((n) => n.toLowerCase().contains('.heic')), isFalse);
  });

  test('[REQ-DOC-003] ZIP plan has no hidden 5000-file cap', () {
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    const n = 5001;
    var i = 0;
    while (i < n) {
      store.add(
        LocalDocument(
          id: DocumentId('d$i'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/f$i.pdf'),
          size: StorageBytes(1),
          kind: LocalDocKind.petDocument,
        ),
      );
      i++;
    }
    final pkg = ExportPackage.plan(
      store: store,
      scope: const HouseholdExportScope(),
      fileExists: (_) => true,
    );
    expect(pkg.entries.length, n);
  });

  test('[REQ-DOC-003] OS backup guidance says files live in Müru on every device', () {
    const g = OsBackupGuidance(includeDocumentsInOsBackup: true);
    expect(g.householdFilesLiveInMuru, isTrue);
    expect(g.phoneBackupIsExtra, isTrue);
    expect(g.filesAreEncrypted, isTrue);
    expect(HouseholdFileCopy.shareCaution, contains('trust'));
    expect(HouseholdFileCopy.encryptedNotice.toLowerCase(), contains('encrypted'));
    expect(
      HouseholdFileCopy.liveOnEveryDevice.toLowerCase(),
      contains('every device'),
    );
  });
}
