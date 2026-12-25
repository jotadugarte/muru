import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PET-002, REQ-PET-003 — Primer producto pet profile + archive (PP-3/4/10)
void main() {
  group('Pet full profile [REQ-PET-002]', () {
    test('[REQ-PET-002] holds docx profile fields without breed', () {
      final pet = PetProfile(
        id: PetId('pet1'),
        householdId: HouseholdId('h1'),
        species: SpeciesCode('cat'),
        name: 'Michi',
        physique: 'slim',
        ageLabel: '3y',
        personality: 'curious',
        likes: 'sunbeams',
        fears: 'vacuum',
        treatsToysFood: 'chicken; ball; wet',
        careInstructions: 'soft brush only',
        medicalNotes: 'allergic to X',
        photo: PhotoRef('/data/michi.jpg'),
        archived: false,
      );
      expect(pet.species.value, 'cat');
      expect(pet.physique, 'slim');
      expect(pet.photo.path, '/data/michi.jpg');
      expect(pet.archived, isFalse);
      expect(pet.hasBreedField, isFalse);
    });
  });

  group('Archive / restore [REQ-PET-003]', () {
    test('[REQ-PET-003] archive never hard-deletes; restore when seats free', () {
      final roster = PetRoster(
        householdId: HouseholdId('h1'),
        maxActivePets: 2,
      );
      final a = _pet('a');
      final b = _pet('b');
      final c = _pet('c');
      roster.addActive(a);
      roster.addActive(b);
      expect(roster.activeCount, 2);

      roster.archive(
        petId: PetId('a'),
        actor: ParticipantId('p-member'),
      );
      expect(roster.activeCount, 1);
      expect(roster.contains(PetId('a')), isTrue);
      expect(roster.isArchived(PetId('a')), isTrue);

      roster.addActive(c);
      expect(roster.activeCount, 2);

      expect(
        () => roster.restore(
          petId: PetId('a'),
          actor: ParticipantId('p-member'),
        ),
        throwsA(isA<PetQuotaExceededException>()),
      );

      roster.archive(petId: PetId('c'), actor: ParticipantId('p-owner'));
      roster.restore(petId: PetId('a'), actor: ParticipantId('p-member'));
      expect(roster.isArchived(PetId('a')), isFalse);
      expect(roster.activeCount, 2);
    });

    test('[REQ-PET-003] downgrade chooser enforces active <= quota; any Participante', () {
      final roster = PetRoster(
        householdId: HouseholdId('h1'),
        maxActivePets: 4,
      );
      for (final id in ['1', '2', '3', '4']) {
        roster.addActive(_pet(id));
      }
      roster.applyDowngradeChooser(
        keepActive: [PetId('1'), PetId('2')],
        newMaxActivePets: 2,
        actor: ParticipantId('p-member'),
      );
      expect(roster.activeCount, 2);
      expect(roster.isArchived(PetId('3')), isTrue);
      expect(roster.isArchived(PetId('4')), isTrue);
      expect(roster.contains(PetId('3')), isTrue);
    });

    test('[REQ-PET-003] chooser rejects keeping more than new quota', () {
      final roster = PetRoster(
        householdId: HouseholdId('h1'),
        maxActivePets: 3,
      );
      roster.addActive(_pet('1'));
      roster.addActive(_pet('2'));
      roster.addActive(_pet('3'));
      expect(
        () => roster.applyDowngradeChooser(
          keepActive: [PetId('1'), PetId('2'), PetId('3')],
          newMaxActivePets: 2,
          actor: ParticipantId('p1'),
        ),
        throwsA(isA<PetQuotaExceededException>()),
      );
    });
  });
}

PetProfile _pet(String id) => PetProfile(
      id: PetId(id),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('dog'),
      name: 'Pet$id',
      physique: 'medium',
      ageLabel: '1y',
      personality: 'calm',
      likes: 'walks',
      fears: 'thunder',
      treatsToysFood: 'kibble',
      careInstructions: 'daily walk',
      medicalNotes: 'none',
      photo: PhotoRef('/p/$id.jpg'),
      archived: false,
    );
