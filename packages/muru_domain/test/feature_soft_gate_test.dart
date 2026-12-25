import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PLAN-004 — soft gate + reuse archive-on-downgrade / doc ceiling.
void main() {
  group('FeatureSoftGate [REQ-PLAN-004]', () {
    test('[REQ-PLAN-002] feature false soft-gates without deleting retained payloads', () {
      final store = SoftGatedFeatureStore();
      store.retainPayload(FeatureFlagKey.ai, 'draft-ai-session');
      final gate = FeatureSoftGate(
        entitlements: PlanFeatureEntitlements(
          features: const {'ai': false, 'plusPermissions': true},
        ),
      );

      expect(gate.mayEnter(FeatureFlagKey.ai), isFalse);
      expect(gate.mayEnter(FeatureFlagKey.plusPermissions), isTrue);
      expect(store.payloadFor(FeatureFlagKey.ai), 'draft-ai-session');
      expect(store.deleteCount, 0);
    });

    test('[REQ-PET-003] pet shrink still uses PlanDowngradeArchiveUseCase (REQ-PET-003)', () {
      final roster = PetRoster(
        householdId: HouseholdId('h1'),
        maxActivePets: 2,
      );
      final a = PetId('a');
      final b = PetId('b');
      final actor = ParticipantId('p1');
      PetProfile profile(PetId id, String name) => PetProfile(
            id: id,
            householdId: HouseholdId('h1'),
            species: SpeciesCode('dog'),
            name: name,
            physique: 'm',
            ageLabel: '1y',
            personality: 'c',
            likes: 'l',
            fears: 'f',
            treatsToysFood: 't',
            careInstructions: 'i',
            medicalNotes: 'n',
            photo: PhotoRef('/$name.jpg'),
            archived: false,
          );
      roster.addActive(profile(a, 'A'));
      roster.addActive(profile(b, 'B'));

      final downgrade = PlanDowngradeArchiveUseCase(roster: roster);
      downgrade.run(
        keepActive: [a],
        newMaxActivePets: 1,
        actor: actor,
      );

      expect(roster.activeCount, 1);
      expect(roster.isArchived(b), isTrue);
      expect(roster.isArchived(a), isFalse);
    });

    test('[REQ-DOC-007] max file size shrink keeps old files; new oversize uploads fail', () {
      final store = LocalDocumentStore(limit: StorageBytes(100));
      store.add(
        LocalDocument(
          id: DocumentId('d1'),
          petId: PetId('p1'),
          mimeType: MimeType.pdf,
          path: FilePath('/tmp/a.pdf'),
          size: StorageBytes(80),
          kind: LocalDocKind.petDocument,
        ),
      );
      store.applyPlanMaxFileSize(StorageBytes(50));
      expect(store.metadataForSync().length, 1);
      expect(
        () => store.add(
          LocalDocument(
            id: DocumentId('d2'),
            petId: PetId('p1'),
            mimeType: MimeType.pdf,
            path: FilePath('/tmp/b.pdf'),
            size: StorageBytes(80),
            kind: LocalDocKind.petDocument,
          ),
        ),
        throwsA(isA<FileTooLargeException>()),
      );
    });
  });
}
