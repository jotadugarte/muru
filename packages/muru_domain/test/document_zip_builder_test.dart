import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-003 — ZIP build + cleanup contract (Pending #7)
void main() {
  test('[REQ-DOC-003] builds zip with included files and manifest; skips missing', () {
    final store = LocalDocumentStore(limit: StorageBytes(10000));
    store.add(
      LocalDocument(
        id: DocumentId('a'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/a.pdf'),
        size: StorageBytes(3),
        kind: LocalDocKind.petDocument,
      ),
    );
    store.add(
      LocalDocument(
        id: DocumentId('b'),
        petId: PetId('luna'),
        mimeType: MimeType.png,
        path: FilePath('/missing.png'),
        size: StorageBytes(1),
        kind: LocalDocKind.health,
      ),
    );
    final pkg = ExportPackage.plan(
      store: store,
      scope: const HouseholdExportScope(),
      fileExists: (p) => p.value == '/a.pdf',
    );
    final beforeBudget = store.totalBytes.value;
    final zip = DocumentZipBuilder().build(
      package: pkg,
      bytesForPath: (p) {
        expect(p.value, '/a.pdf');
        return utf8.encode('PDF');
      },
    );
    expect(zip, isA<Uint8List>());
    expect(store.totalBytes.value, beforeBudget);

    final decoded = ZipDecoder().decodeBytes(zip);
    final names = decoded.map((f) => f.name).toSet();
    expect(names.any((n) => n.endsWith('petDocument-a.pdf')), isTrue);
    expect(names.contains('manifest.json'), isTrue);
    expect(names.any((n) => n.contains('missing')), isFalse);
  });
}
