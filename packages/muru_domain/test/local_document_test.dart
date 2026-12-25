import 'dart:io';

import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-001 — local docs + photo bytes (PP-5=A, FC-2=B)
void main() {
  group('LocalDocument [REQ-DOC-001]', () {
    test('[REQ-DOC-001] accepts pdf/jpeg/png device paths for pet docs and photo', () {
      final store = LocalDocumentStore(limit: StorageBytes(1000));
      store.add(
        LocalDocument(
          id: DocumentId('d1'),
          petId: PetId('a'),
          mimeType: MimeType.pdf,
          path: FilePath('/docs/a.pdf'),
          size: StorageBytes(100),
          kind: LocalDocKind.petDocument,
        ),
      );
      store.setProfilePhoto(
        petId: PetId('a'),
        path: FilePath('/photos/a.jpg'),
        size: StorageBytes(50),
        mimeType: MimeType.jpeg,
      );
      expect(store.documentsFor(PetId('a')).length, 1);
      expect(store.profilePhoto(PetId('a'))!.mimeType, MimeType.jpeg);
      expect(store.totalBytes.value, 150);
    });

    test('[REQ-DOC-007] plan max file size blocks a new oversize add without forced delete', () {
      final store = LocalDocumentStore(limit: StorageBytes(100));
      store.add(
        LocalDocument(
          id: DocumentId('d1'),
          petId: PetId('a'),
          mimeType: MimeType.png,
          path: FilePath('/d1.png'),
          size: StorageBytes(80),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(
        () => store.add(
          LocalDocument(
            id: DocumentId('d2'),
            petId: PetId('a'),
            mimeType: MimeType.png,
            path: FilePath('/d2.png'),
            size: StorageBytes(130),
            kind: LocalDocKind.petDocument,
          ),
        ),
        throwsA(isA<FileTooLargeException>()),
      );
      expect(store.documentsFor(PetId('a')).length, 1);
    });

    test('[REQ-SYNC-001] binary payload is never marked for sync', () {
      final store = LocalDocumentStore(limit: StorageBytes(1000));
      store.add(
        LocalDocument(
          id: DocumentId('d1'),
          petId: PetId('a'),
          mimeType: MimeType.pdf,
          path: FilePath('/d1.pdf'),
          size: StorageBytes(10),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(store.syncableBinaryPayloads(), isEmpty);
      expect(store.metadataForSync().single.id, DocumentId('d1'));
    });

    test('[REQ-DOC-001] already stored larger files can be remembered after the cap shrinks',
        () {
      final store = LocalDocumentStore(limit: StorageBytes(100));
      store.applyPlanMaxFileSize(StorageBytes(10));
      store.rememberStored(
        LocalDocument(
          id: DocumentId('kept-big'),
          petId: PetId('a'),
          mimeType: MimeType.pdf,
          path: FilePath('/cache/kept-big'),
          size: StorageBytes(80),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(store.documentsFor(PetId('a')).single.id.value, 'kept-big');
    });

    test('[REQ-DOC-005] allLocalDocuments loop has a hard upper bound', () {
      final src = File('lib/src/local_document.dart').readAsStringSync();
      final start = src.indexOf('List<LocalDocument> allLocalDocuments()');
      expect(start, greaterThanOrEqualTo(0));
      final body = src.substring(start, src.indexOf('List<Never> syncableBinaryPayloads'));
      expect(body, contains('if (n >= max) break;'));
    });
  });
}
