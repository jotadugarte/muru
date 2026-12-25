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

/// REQ-INC-004 / REQ-INC-005 — permissions, archive, feeding prompt
void main() {
  group('Incident permissions + feeding prompt [REQ-INC-004][REQ-INC-005]', () {
    test('[REQ-INC-004] any Participante may write on active pet', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      final gate = IncidentWriteGate(roster: roster);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('member-2'),
        ),
        returnsNormally,
      );
      expect(gate.canRead(petId: PetId('a')), isTrue);
    });

    test('[REQ-PET-003] archived pet rejects writes and bridge; reads OK', () {
      final roster =
          PetRoster(householdId: HouseholdId('h1'), maxActivePets: 2);
      roster.addActive(_pet(archived: false));
      roster.archive(petId: PetId('a'), actor: ParticipantId('p1'));
      final gate = IncidentWriteGate(roster: roster);
      expect(gate.canRead(petId: PetId('a')), isTrue);
      expect(
        () => gate.assertWritable(
          petId: PetId('a'),
          actor: ParticipantId('p1'),
        ),
        throwsA(isA<ArchivedPetSaludWriteException>()),
      );
    });

    test('[REQ-FEED-001] feeding didNotEat prompt: accept creates did_not_eat; decline silent',
        () {
      final book = IncidentBook();
      final feeding = FeedingBook();
      feeding.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s1'),
          petId: PetId('a'),
          label: 'morning',
          portion: PortionAmount(value: 50, unit: 'g'),
        ),
      );
      feeding.complete(
        scheduleId: FeedingScheduleId('s1'),
        petId: PetId('a'),
        outcome: FeedingOutcome.didNotEat,
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 11, 8),
      );
      const prompt = FeedingDidNotEatIncidentPrompt();
      expect(
        prompt.shouldOffer(outcome: FeedingOutcome.didNotEat),
        isTrue,
      );
      expect(prompt.shouldOffer(outcome: FeedingOutcome.ateAll), isFalse);

      prompt.decline();
      expect(book.forPet(PetId('a')), isEmpty);
      expect(feeding.latestLog(FeedingScheduleId('s1'))!.outcome,
          FeedingOutcome.didNotEat);

      prompt.accept(
        book: book,
        id: IncidentId('from-feed'),
        petId: PetId('a'),
        author: ParticipantId('p1'),
        occurredAt: DateTime.utc(2026, 12, 11, 8),
      );
      expect(book.forPet(PetId('a')).single.kind, IncidentKindCode.didNotEat);
      expect(book.forPet(PetId('a')).single.kind.wire, 'did_not_eat');
    });
  });
}
