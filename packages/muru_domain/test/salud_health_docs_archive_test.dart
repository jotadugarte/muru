import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet({required bool archived}) => PetProfile(
      id: PetId('a'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: 'Michi',
      physique: '',
      ageLabel: '',
      personality: '',
      likes: '',
      fears: '',
      treatsToysFood: '',
      careInstructions: '',
      medicalNotes: '',
      photo: PhotoRef(''),
      archived: archived,
    );

/// REQ-SAL-007 / REQ-SAL-008 — health vault + archive read-only
void main() {
  group('Health LocalDocument + archive [REQ-SAL-007][REQ-SAL-008]', () {
    test('[REQ-SAL-007] health kind filters vault; per-file cap applies', () {
      final store = LocalDocumentStore(limit: StorageBytes(1000));
      store.add(
        LocalDocument(
          id: DocumentId('g1'),
          petId: PetId('a'),
          mimeType: MimeType.pdf,
          path: FilePath('/docs/g.pdf'),
          size: StorageBytes(100),
          kind: LocalDocKind.petDocument,
        ),
      );
      store.add(
        LocalDocument(
          id: DocumentId('h1'),
          petId: PetId('a'),
          mimeType: MimeType.jpeg,
          path: FilePath('/docs/h.jpg'),
          size: StorageBytes(200),
          kind: LocalDocKind.health,
        ),
      );
      expect(store.healthVaultFor(PetId('a')).single.id.value, 'h1');
      expect(store.totalBytes.value, 300);
      expect(store.syncableBinaryPayloads(), isEmpty);
      expect(
        () => store.add(
          LocalDocument(
            id: DocumentId('too-big'),
            petId: PetId('a'),
            mimeType: MimeType.pdf,
            path: FilePath('/docs/x.pdf'),
            size: StorageBytes(1100),
            kind: LocalDocKind.health,
          ),
        ),
        throwsA(isA<FileTooLargeException>()),
      );
    });

    test('[REQ-SAL-008] archived pet: reads OK, writes rejected; active Participante writes', () {
      final roster = PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      final gate = SaludWriteGate(roster: roster);
      expect(gate.canRead(petId: PetId('a')), isTrue);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('member-1'),
        ),
        returnsNormally,
      );

      roster.archive(petId: PetId('a'), actor: ParticipantId('member-1'));
      expect(gate.canRead(petId: PetId('a')), isTrue);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('member-1'),
        ),
        throwsA(isA<ArchivedPetSaludWriteException>()),
      );
    });
  });
}
