import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-001 / REQ-DOC-006 / REQ-DOC-007 / REQ-SAL-005
void main() {
  const cap = 10 * 1024 * 1024;
  final converter = FakeHeicConverter(jpegBytes: List<int>.filled(100, 1));

  HouseholdDocumentUpload upload({
    int maxFileSizeBytes = cap,
    HeicConverter? heic,
  }) {
    return HouseholdDocumentUpload(
      maxFileSizeBytes: StorageBytes(maxFileSizeBytes),
      heicConverter: heic ?? converter,
    );
  }

  LocalDocumentStore store({int maxFile = cap}) =>
      LocalDocumentStore(limit: StorageBytes(maxFile));

  group('Household document rules [REQ-DOC-001]', () {
    test('[REQ-DOC-006] accepts pdf jpeg png and heic upload MIME', () {
      expect(MimeType.pdf.isUploadAllowed, isTrue);
      expect(MimeType.jpeg.isUploadAllowed, isTrue);
      expect(MimeType.png.isUploadAllowed, isTrue);
      expect(MimeType.heic.isUploadAllowed, isTrue);
    });

    test('[REQ-DOC-005] rejects other types with a notice and no upload', () {
      expect(
        () => upload().prepare(
          id: DocumentId('d1'),
          petId: PetId('luna'),
          mimeType: MimeType.fromWire('gif'),
          bytes: const [1, 2, 3],
          kind: LocalDocKind.petDocument,
        ),
        throwsA(isA<UnsupportedDocumentTypeException>()),
      );
    });

    test('[REQ-DOC-006] HEIC becomes jpeg and original is not kept', () async {
      final prepared = await upload().prepare(
        id: DocumentId('photo'),
        petId: PetId('luna'),
        mimeType: MimeType.heic,
        bytes: const [9, 9, 9, 9],
        kind: LocalDocKind.profilePhoto,
      );
      expect(prepared.mimeType, MimeType.jpeg);
      expect(prepared.bytes, converter.jpegBytes);
      expect(prepared.bytes, isNot(equals(const [9, 9, 9, 9])));
    });

    test('[REQ-DOC-001] stored size uses 1024×1024; exact cap allowed; one byte over rejected',
        () {
      const exact = 10 * 1024 * 1024;
      expect(
        () => upload().assertFits(StorageBytes(exact)),
        returnsNormally,
      );
      expect(
        () => upload().assertFits(StorageBytes(exact + 1)),
        throwsA(isA<FileTooLargeException>()),
      );
    });

    test('[REQ-DOC-007] no hidden 5000-file cap', () {
      final s = store();
      const n = 5001;
      for (var i = 0; i < n; i++) {
        s.add(
          LocalDocument(
            id: DocumentId('d$i'),
            petId: PetId('luna'),
            mimeType: MimeType.pdf,
            path: FilePath('/docs/d$i.pdf'),
            size: StorageBytes(1),
            kind: LocalDocKind.petDocument,
          ),
        );
      }
      expect(s.allLocalDocuments().length, n);
    });

    test('[REQ-DOC-001] no per-device total cap', () {
      final s = store(maxFile: 100);
      s.add(
        LocalDocument(
          id: DocumentId('d1'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/d1.pdf'),
          size: StorageBytes(80),
          kind: LocalDocKind.petDocument,
        ),
      );
      s.add(
        LocalDocument(
          id: DocumentId('d2'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/d2.pdf'),
          size: StorageBytes(80),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(s.documentsFor(PetId('luna')).length, 2);
      expect(s.totalBytes.value, 160);
    });

    test('[REQ-DOC-005] first successful store of the same DocumentId wins', () {
      final s = store();
      s.add(
        LocalDocument(
          id: DocumentId('same'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/first.pdf'),
          size: StorageBytes(10),
          kind: LocalDocKind.petDocument,
        ),
      );
      s.add(
        LocalDocument(
          id: DocumentId('same'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/second.pdf'),
          size: StorageBytes(20),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(s.documentsFor(PetId('luna')), hasLength(1));
      expect(s.documentsFor(PetId('luna')).single.path.value, '/first.pdf');
    });

    test('[REQ-DOC-005] delete removes the household file', () {
      final s = store();
      s.add(
        LocalDocument(
          id: DocumentId('gone'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/gone.pdf'),
          size: StorageBytes(10),
          kind: LocalDocKind.health,
        ),
      );
      s.delete(DocumentId('gone'));
      expect(s.documentsFor(PetId('luna')), isEmpty);
    });

    test('[REQ-DOC-005] archived pet rejects upload and delete', () {
      final gate = HouseholdDocumentWriteGate();
      expect(
        () => gate.assertWritable(archived: true),
        throwsA(isA<ArchivedPetDocumentWriteException>()),
      );
      expect(() => gate.assertWritable(archived: false), returnsNormally);
    });

    test('[REQ-SAL-005] lab row stays if its PDF is deleted and attachment is marked missing',
        () {
      final labs = LabResultBook();
      labs.add(
        LabResult(
          id: LabResultId('lab1'),
          petId: PetId('luna'),
          title: 'Hemograma',
          recordedAt: DateTime.utc(2026, 1, 1),
          analytes: const [],
          attachmentId: DocumentId('pdf1'),
        ),
      );
      labs.markAttachmentMissing(DocumentId('pdf1'));
      final lab = labs.get(LabResultId('lab1'))!;
      expect(lab.title, 'Hemograma');
      expect(lab.attachmentId, isNull);
      expect(lab.attachmentMissing, isTrue);
    });

    test('[REQ-DOC-007] plan max shrink does not delete old oversize files', () {
      final s = store(maxFile: 200);
      s.add(
        LocalDocument(
          id: DocumentId('old'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/old.pdf'),
          size: StorageBytes(150),
          kind: LocalDocKind.petDocument,
        ),
      );
      s.applyPlanMaxFileSize(StorageBytes(100));
      expect(s.documentsFor(PetId('luna')).single.id.value, 'old');
      expect(
        () => s.add(
          LocalDocument(
            id: DocumentId('new'),
            petId: PetId('luna'),
            mimeType: MimeType.pdf,
            path: FilePath('/new.pdf'),
            size: StorageBytes(120),
            kind: LocalDocKind.petDocument,
          ),
        ),
        throwsA(isA<FileTooLargeException>()),
      );
    });

    test('HEIC over cap with JPG that fits uploads JPG [REQ-DOC-006]', () async {
      final heic = FakeHeicConverter(jpegBytes: List<int>.filled(50, 2));
      final prepared = await upload(maxFileSizeBytes: 80, heic: heic).prepare(
        id: DocumentId('h1'),
        petId: PetId('luna'),
        mimeType: MimeType.heic,
        bytes: List<int>.filled(200, 9),
        kind: LocalDocKind.petDocument,
      );
      expect(prepared.mimeType, MimeType.jpeg);
      expect(prepared.size.value, 50);
    });

    test('HEIC conversion fail: notice, no upload [REQ-DOC-006]', () async {
      expect(
        () => upload(heic: FailingHeicConverter()).prepare(
          id: DocumentId('h2'),
          petId: PetId('luna'),
          mimeType: MimeType.heic,
          bytes: const [1, 2, 3],
          kind: LocalDocKind.petDocument,
        ),
        throwsA(isA<HeicConversionFailedException>()),
      );
    });
  });
}
