import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-004 — clinical notes as human records
void main() {
  group('ClinicalNote [REQ-SAL-004]', () {
    test('[REQ-SAL-005] stores note with label and author; optional links', () {
      final book = ClinicalNoteBook();
      book.add(
        ClinicalNote(
          id: ClinicalNoteId('n1'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          label: ClinicalNoteLabel.diagnosisRecord,
          title: 'Vet visit',
          body: 'Otitis externa recorded by caregiver',
          recordedAt: DateTime.utc(2026, 12, 1),
          linkedEventId: CalendarEventId('e1'),
          linkedLabResultId: LabResultId('lab1'),
        ),
      );
      final note = book.forPet(PetId('a')).single;
      expect(note.label, ClinicalNoteLabel.diagnosisRecord);
      expect(note.author.value, 'p1');
      expect(note.linkedEventId?.value, 'e1');
      expect(note.linkedLabResultId?.value, 'lab1');
    });

    test('[REQ-SAL-004] refuses auto-diagnosis', () {
      final book = ClinicalNoteBook();
      expect(
        () => book.autoDiagnose(petId: PetId('a'), text: 'flu'),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
