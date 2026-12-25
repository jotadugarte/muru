import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-007 / REQ-PLAN-002
void main() {
  group('Plan file caps [REQ-DOC-007]', () {
    test('[REQ-DOC-007] each plan has max file size and upload pace defaults', () {
      final tier = DomainPlanTierConfig(
        id: PlanTier.free,
        maxSeats: 2,
        maxLocalDocumentBytes: 5 * 1024 * 1024,
        maxPets: 2,
        features: const {'ai': false, 'plusPermissions': false},
      );
      expect(tier.maxFileSizeBytes, 10 * 1024 * 1024);
      expect(tier.uploadPaceFiles, 20);
      expect(tier.uploadPaceWindowMinutes, 10);
    });

    test('[REQ-DOC-007] admin can change one plan without changing others', () {
      final free = DomainPlanTierConfig(
        id: PlanTier.free,
        maxSeats: 2,
        maxLocalDocumentBytes: 5 * 1024 * 1024,
        maxPets: 2,
        maxFileSizeBytes: 2 * 1024 * 1024,
        uploadPaceFiles: 5,
        uploadPaceWindowMinutes: 10,
        features: const {'ai': false, 'plusPermissions': false},
      );
      final family = DomainPlanTierConfig(
        id: PlanTier.family,
        maxSeats: 4,
        maxLocalDocumentBytes: 5 * 1024 * 1024,
        maxPets: 4,
        features: const {'ai': false, 'plusPermissions': false},
      );
      expect(free.maxFileSizeBytes, 2 * 1024 * 1024);
      expect(family.maxFileSizeBytes, 10 * 1024 * 1024);
      expect(free.uploadPaceFiles, 5);
      expect(family.uploadPaceFiles, 20);
    });

    test('[REQ-PLAN-002] old maxLocalDocumentBytes no longer limits household files', () {
      final store = LocalDocumentStore(
        limit: StorageBytes(10 * 1024 * 1024),
      );
      store.add(
        LocalDocument(
          id: DocumentId('big-total'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/a.pdf'),
          size: StorageBytes(6 * 1024 * 1024),
          kind: LocalDocKind.petDocument,
        ),
      );
      store.add(
        LocalDocument(
          id: DocumentId('big-total-2'),
          petId: PetId('luna'),
          mimeType: MimeType.pdf,
          path: FilePath('/b.pdf'),
          size: StorageBytes(6 * 1024 * 1024),
          kind: LocalDocKind.petDocument,
        ),
      );
      expect(store.totalBytes.value, greaterThan(5 * 1024 * 1024));
    });

    test('[REQ-DOC-007] exceeding pace pauses only that person until window is back under pace',
        () {
      final pace = UploadPaceBook(
        maxFiles: 2,
        window: const Duration(minutes: 10),
      );
      final t0 = DateTime.utc(2026, 1, 1, 12);
      expect(pace.allow(userId: UserId('maria'), now: t0), isTrue);
      pace.record(userId: UserId('maria'), now: t0);
      pace.record(userId: UserId('maria'), now: t0.add(const Duration(minutes: 1)));
      expect(
        pace.allow(
          userId: UserId('maria'),
          now: t0.add(const Duration(minutes: 2)),
        ),
        isFalse,
      );
      expect(
        pace.allow(
          userId: UserId('pedro'),
          now: t0.add(const Duration(minutes: 2)),
        ),
        isTrue,
      );
      expect(
        pace.allow(
          userId: UserId('maria'),
          now: t0.add(const Duration(minutes: 11)),
        ),
        isTrue,
      );
    });
  });
}
