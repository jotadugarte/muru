import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-CARE-001 — CareTask core + pet isolation
void main() {
  group('CareTask core [REQ-CARE-001]', () {
    test('[REQ-CARE-001] requires CareTaskId and PetId; optional schedule', () {
      expect(() => CareTaskId(''), throwsArgumentError);
      final task = CareTask(
        id: CareTaskId('t1'),
        petId: PetId('pet1'),
        title: 'Brush coat',
        scheduleHint: CareTaskScheduleHint('daily'),
      );
      expect(task.petId.value, 'pet1');
      expect(task.scheduleHint!.value, 'daily');
    });

    test('[REQ-CARE-001] completing pet A never completes pet B; attribution recorded', () {
      final book = CareTaskBook();
      book.add(
        CareTask(id: CareTaskId('a1'), petId: PetId('a'), title: 'Walk'),
      );
      book.add(
        CareTask(id: CareTaskId('b1'), petId: PetId('b'), title: 'Walk'),
      );
      book.complete(
        taskId: CareTaskId('a1'),
        petId: PetId('a'),
        completedBy: ParticipantId('p1'),
        at: DateTime.utc(2026, 12, 12, 10),
      );
      expect(book.isCompleted(CareTaskId('a1')), isTrue);
      expect(book.isCompleted(CareTaskId('b1')), isFalse);
      expect(book.latestCompletion(CareTaskId('a1'))!.completedBy.value, 'p1');
      expect(book.forPet(PetId('b')).single.id.value, 'b1');
    });

    test('[REQ-CARE-001] pet mismatch on complete is rejected', () {
      final book = CareTaskBook();
      book.add(
        CareTask(id: CareTaskId('a1'), petId: PetId('a'), title: 'Walk'),
      );
      expect(
        () => book.complete(
          taskId: CareTaskId('a1'),
          petId: PetId('b'),
          completedBy: ParticipantId('p1'),
          at: DateTime.utc(2026, 12, 12),
        ),
        throwsA(isA<CareTaskPetMismatchException>()),
      );
    });

    test('[REQ-CARE-001] suggestion chips are optional never required', () {
      const chips = CareTaskSuggestionChips();
      for (final chip in CareTaskSuggestionChips.defaults) {
        expect(chips.isRequired(chip), isFalse);
        expect(chips.isKnown(chip), isTrue);
      }
    });
  });
}
