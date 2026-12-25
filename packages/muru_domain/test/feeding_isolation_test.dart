import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-FEED-001 — multi-schedule feeding isolation (PP-6=A)
void main() {
  group('Feeding isolation [REQ-FEED-001]', () {
    test('[REQ-FEED-001] multi-schedule per pet; complete A never completes B', () {
      final book = FeedingBook();
      book.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s-a1'),
          petId: PetId('a'),
          label: 'morning',
          portion: PortionAmount(value: 50, unit: 'g'),
        ),
      );
      book.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s-a2'),
          petId: PetId('a'),
          label: 'evening',
          portion: PortionAmount(value: 40, unit: 'g'),
        ),
      );
      book.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s-b1'),
          petId: PetId('b'),
          label: 'morning',
          portion: PortionAmount(value: 30, unit: 'g'),
        ),
      );
      expect(book.schedulesFor(PetId('a')).length, 2);

      book.complete(
        scheduleId: FeedingScheduleId('s-a1'),
        petId: PetId('a'),
        outcome: FeedingOutcome.ateAll,
        note: 'good',
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 11, 8),
      );

      expect(book.isCompleted(FeedingScheduleId('s-a1')), isTrue);
      expect(book.isCompleted(FeedingScheduleId('s-b1')), isFalse);
      expect(book.isCompleted(FeedingScheduleId('s-a2')), isFalse);

      final log = book.latestLog(FeedingScheduleId('s-a1'))!;
      expect(log.outcome, FeedingOutcome.ateAll);
      expect(log.note, 'good');
      expect(log.completedBy, ParticipantId('p1'));
    });

    test('[REQ-FEED-001] supports left_some and did_not_eat outcomes', () {
      final book = FeedingBook();
      book.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s1'),
          petId: PetId('a'),
          label: 'lunch',
          portion: PortionAmount(value: 1, unit: 'cup'),
        ),
      );
      book.complete(
        scheduleId: FeedingScheduleId('s1'),
        petId: PetId('a'),
        outcome: FeedingOutcome.leftSome,
        completedBy: ParticipantId('p2'),
        at: DateTime.utc(2026, 12, 11, 12),
      );
      expect(book.latestLog(FeedingScheduleId('s1'))!.outcome, FeedingOutcome.leftSome);

      book.complete(
        scheduleId: FeedingScheduleId('s1'),
        petId: PetId('a'),
        outcome: FeedingOutcome.didNotEat,
        note: 'sick',
        completedBy: ParticipantId('p2'),
        at: DateTime.utc(2026, 12, 11, 13),
      );
      expect(
        book.latestLog(FeedingScheduleId('s1'))!.outcome,
        FeedingOutcome.didNotEat,
      );
    });

    test('[REQ-FEED-001] rejects completing schedule for wrong pet', () {
      final book = FeedingBook();
      book.addSchedule(
        FeedingSchedule(
          id: FeedingScheduleId('s-a'),
          petId: PetId('a'),
          label: 'morning',
          portion: PortionAmount(value: 10, unit: 'g'),
        ),
      );
      expect(
        () => book.complete(
          scheduleId: FeedingScheduleId('s-a'),
          petId: PetId('b'),
          outcome: FeedingOutcome.ateAll,
          completedBy: ParticipantId('p1'),
          at: DateTime.utc(2026, 12, 11),
        ),
        throwsA(isA<FeedingPetMismatchException>()),
      );
    });
  });
}
