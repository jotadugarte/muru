import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

PetProfile _pet({required bool archived}) => PetProfile(
      id: PetId('a'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('cat'),
      name: 'Luna',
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

/// REQ-CARE-002 — archive write reject
void main() {
  group('CareTask permissions [REQ-CARE-002]', () {
    test('[REQ-CARE-002] any Participante may write on active pet', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      final gate = CareTaskWriteGate(roster: roster);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('member-2'),
        ),
        returnsNormally,
      );
      expect(gate.canRead(petId: PetId('a')), isTrue);
    });

    test('[REQ-CARE-002] archived pet rejects CareTask writes; reads OK', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      roster.archive(petId: PetId('a'), actor: ParticipantId('p1'));
      final gate = CareTaskWriteGate(roster: roster);
      expect(gate.canRead(petId: PetId('a')), isTrue);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('p1'),
        ),
        throwsA(isA<ArchivedPetHogarWriteException>()),
      );
    });
  });
}
