import 'dart:io';

import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-003 / REQ-DOC-004 — backup/export planning (Pending #7)
void main() {
  LocalDocumentStore storeWithTwoPets() {
    final store = LocalDocumentStore(limit: StorageBytes(10000));
    store.add(
      LocalDocument(
        id: DocumentId('lab-luna'),
        petId: PetId('luna'),
        mimeType: MimeType.pdf,
        path: FilePath('/docs/luna-lab.pdf'),
        size: StorageBytes(100),
        kind: LocalDocKind.health,
      ),
    );
    store.add(
      LocalDocument(
        id: DocumentId('note-max'),
        petId: PetId('max'),
        mimeType: MimeType.png,
        path: FilePath('/docs/max.png'),
        size: StorageBytes(50),
        kind: LocalDocKind.petDocument,
      ),
    );
    store.setProfilePhoto(
      petId: PetId('luna'),
      path: FilePath('/photos/luna.jpg'),
      size: StorageBytes(20),
      mimeType: MimeType.jpeg,
    );
    return store;
  }

  group('ExportPackage [REQ-DOC-003]', () {
    test('[REQ-DOC-003] household scope includes all pets docs and photos', () {
      final store = storeWithTwoPets();
      final pkg = ExportPackage.plan(
        store: store,
        scope: const HouseholdExportScope(),
        fileExists: (_) => true,
      );
      expect(pkg.entries.length, 3);
      expect(pkg.included.length, 3);
      expect(pkg.isEmpty, isFalse);
      expect(
        pkg.entries.map((e) => e.petId.value).toSet(),
        {'luna', 'max'},
      );
    });

    test('[REQ-DOC-003] per-pet scope filters to one pet', () {
      final store = storeWithTwoPets();
      final pkg = ExportPackage.plan(
        store: store,
        scope: PetExportScope(PetId('luna')),
        fileExists: (_) => true,
      );
      expect(pkg.entries.length, 2);
      expect(pkg.entries.every((e) => e.petId == PetId('luna')), isTrue);
    });

    test('[REQ-DOC-003] empty store yields empty package', () {
      final store = LocalDocumentStore(limit: StorageBytes(1000));
      final pkg = ExportPackage.plan(
        store: store,
        scope: const HouseholdExportScope(),
        fileExists: (_) => true,
      );
      expect(pkg.entries, isEmpty);
      expect(pkg.isEmpty, isTrue);
    });

    test('[REQ-DOC-003] missing on-device file is skipped with warn BE-FC-6=A', () {
      final store = storeWithTwoPets();
      final pkg = ExportPackage.plan(
        store: store,
        scope: const HouseholdExportScope(),
        fileExists: (p) => p.value != '/docs/max.png',
      );
      expect(pkg.warnings.single.id, DocumentId('note-max'));
      expect(pkg.included.length, 2);
      expect(pkg.isEmpty, isFalse);
    });

    test('[REQ-DOC-003] all missing yields empty for share purposes', () {
      final store = storeWithTwoPets();
      final pkg = ExportPackage.plan(
        store: store,
        scope: const HouseholdExportScope(),
        fileExists: (_) => false,
      );
      expect(pkg.included, isEmpty);
      expect(pkg.isEmpty, isTrue);
      expect(pkg.warnings.length, 3);
    });

    test('[REQ-DOC-003] export plan loop has a hard upper bound', () {
      final src = File('lib/src/document_export.dart').readAsStringSync();
      final start = src.indexOf('static ExportPackage plan(');
      expect(start, greaterThanOrEqualTo(0));
      final body = src.substring(start, src.indexOf('static List<LocalDocument> _select'));
      expect(body, contains('if (i >= max) break;'));
    });
  });

  group('OsBackupGuidance [REQ-DOC-004]', () {
    test('[REQ-DOC-004] says household files live in Müru; phone backup is extra', () {
      const g = OsBackupGuidance(includeDocumentsInOsBackup: true);
      expect(g.includeDocumentsInOsBackup, isTrue);
      expect(g.householdFilesLiveInMuru, isTrue);
      expect(g.phoneBackupIsExtra, isTrue);
    });
  });
}
