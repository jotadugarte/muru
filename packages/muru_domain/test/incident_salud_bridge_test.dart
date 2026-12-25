import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-INC-003 — INC-3=B optional Salud bridge
void main() {
  group('Incident Salud bridge [REQ-INC-003]', () {
    test('[REQ-INC-003] default no ClinicalNote; flag creates note label only', () {
      final notes = ClinicalNoteBook();
      final book = IncidentBook(notes: notes);
      final without = book.addWithOptionalSaludBridge(
        incident: Incident(
          id: IncidentId('i1'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.vomit,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
        alsoSaveToSalud: false,
      );
      expect(without.clinicalNoteId, isNull);
      expect(notes.forPet(PetId('a')), isEmpty);

      final withBridge = book.addWithOptionalSaludBridge(
        incident: Incident(
          id: IncidentId('i2'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.vomit,
          occurredAt: DateTime.utc(2026, 12, 11),
          note: IncidentNote('vomited after meal'),
        ),
        alsoSaveToSalud: true,
      );
      expect(withBridge.clinicalNoteId, isNotNull);
      final note = notes.get(withBridge.clinicalNoteId!)!;
      expect(note.label, ClinicalNoteLabel.note);
      expect(note.label, isNot(ClinicalNoteLabel.diagnosisRecord));
      expect(note.body, 'vomited after meal');
    });

    test('[REQ-INC-003] delete incident unlinks and keeps ClinicalNote', () {
      final notes = ClinicalNoteBook();
      final book = IncidentBook(notes: notes);
      final stored = book.addWithOptionalSaludBridge(
        incident: Incident(
          id: IncidentId('i3'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.cough,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
        alsoSaveToSalud: true,
        bridgeBody: 'dry cough',
      );
      final noteId = stored.clinicalNoteId!;
      book.delete(IncidentId('i3'));
      expect(book.get(IncidentId('i3')), isNull);
      expect(notes.get(noteId), isNotNull);
      expect(notes.get(noteId)!.label, ClinicalNoteLabel.note);
    });

    test('[REQ-INC-003] bridge never writes meds/plans/weight', () {
      final salud = MinimalSaludLedger();
      final plans = TreatmentPlanBook();
      final weights = WeightChartService(preferredUnit: WeightUnit.kg);
      final book = IncidentBook(salud: salud, plans: plans, weights: weights);
      book.addWithOptionalSaludBridge(
        incident: Incident(
          id: IncidentId('i4'),
          petId: PetId('a'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.lethargy,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
        alsoSaveToSalud: true,
        bridgeBody: 'sleepy',
      );
      expect(salud.medicationHistory(PetId('a')), isEmpty);
      expect(plans.forPet(PetId('a')), isEmpty);
      expect(weights.forPet(PetId('a')), isEmpty);
    });
  });
}
