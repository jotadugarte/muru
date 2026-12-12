import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PET-003 — plan downgrade archive use case
void main() {
  test('member can choose actives and restore when seats free [REQ-PET-003]', () {
    final roster = PetRoster(householdId: HouseholdId('h1'), maxActivePets: 3);
    for (final id in ['1', '2', '3']) {
      roster.addActive(
        PetProfile(
          id: PetId(id),
          householdId: HouseholdId('h1'),
          species: SpeciesCode('dog'),
          name: 'P$id',
          physique: 'm',
          ageLabel: '1y',
          personality: 'c',
          likes: 'l',
          fears: 'f',
          treatsToysFood: 't',
          careInstructions: 'i',
          medicalNotes: 'n',
          photo: PhotoRef('/$id.jpg'),
          archived: false,
        ),
      );
    }
    final useCase = PlanDowngradeArchiveUseCase(roster: roster);
    useCase.run(
      keepActive: [PetId('1')],
      newMaxActivePets: 1,
      actor: ParticipantId('member-1'),
    );
    expect(roster.activeCount, 1);
    expect(roster.isArchived(PetId('2')), isTrue);
    expect(roster.contains(PetId('2')), isTrue);

    // bump seats then restore
    roster.applyDowngradeChooser(
      keepActive: [PetId('1')],
      newMaxActivePets: 2,
      actor: ParticipantId('member-1'),
    );
    useCase.restoreWhenSeatFree(
      petId: PetId('2'),
      actor: ParticipantId('member-1'),
    );
    expect(roster.isArchived(PetId('2')), isFalse);
  });
}
