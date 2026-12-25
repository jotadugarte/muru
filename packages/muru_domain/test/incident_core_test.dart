import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-INC-001 — Incident core + kind whitelist
void main() {
  group('Incident core [REQ-INC-001]', () {
    test('[REQ-INC-001] stores pet-scoped incident with kind wire, occurredAt, author', () {
      final book = IncidentBook();
      book.add(
        Incident(
          id: IncidentId('i1'),
          petId: PetId('pet1'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.vomit,
          occurredAt: DateTime.utc(2026, 12, 11, 15),
        ),
      );
      final row = book.forPet(PetId('pet1')).single;
      expect(row.kind.wire, 'vomit');
      expect(row.author.value, 'p1');
      expect(row.occurredAt, DateTime.utc(2026, 12, 11, 15));
      expect(IncidentKindCode.allowedWires, contains('did_not_eat'));
      expect(IncidentKindCode.fromWire('diarrhea'), IncidentKindCode.diarrhea);
    });

    test('[REQ-INC-001] kind other requires note', () {
      expect(
        () => Incident(
          id: IncidentId('i2'),
          petId: PetId('pet1'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.other,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
        throwsArgumentError,
      );
      final book = IncidentBook();
      book.add(
        Incident(
          id: IncidentId('i3'),
          petId: PetId('pet1'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.other,
          occurredAt: DateTime.utc(2026, 12, 11),
          note: IncidentNote('odd limp'),
        ),
      );
      expect(book.get(IncidentId('i3'))!.note!.value, 'odd limp');
    });

    test('[REQ-INC-001] refuses diagnose; does not mutate Salud meds/plans as side effect', () {
      final salud = MinimalSaludLedger();
      final plans = TreatmentPlanBook();
      final book = IncidentBook(salud: salud, plans: plans);
      salud.addMedication(
        ActiveMedication(
          id: MedicationId('m1'),
          petId: PetId('pet1'),
          name: 'Med',
          doseText: '1',
        ),
      );
      plans.add(
        TreatmentPlanRecord(
          id: TreatmentPlanId('tp1'),
          petId: PetId('pet1'),
          name: 'Plan',
          instructions: 'BID',
          startsAt: DateTime.utc(2026, 1, 1),
          status: TreatmentPlanStatus.active,
        ),
      );
      final medsBefore = salud.medicationHistory(PetId('pet1')).length;
      final plansBefore = plans.forPet(PetId('pet1')).length;
      book.add(
        Incident(
          id: IncidentId('i4'),
          petId: PetId('pet1'),
          author: ParticipantId('p1'),
          kind: IncidentKindCode.cough,
          occurredAt: DateTime.utc(2026, 12, 11),
        ),
      );
      expect(salud.medicationHistory(PetId('pet1')).length, medsBefore);
      expect(plans.forPet(PetId('pet1')).length, plansBefore);
      expect(
        () => book.diagnose(petId: PetId('pet1'), text: 'flu'),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
