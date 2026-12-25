import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-002 — med/vaccine history states; PP-11; guardrails
void main() {
  group('MinimalSalud history states [REQ-SAL-002]', () {
    test('[REQ-SAL-002] active meds and upcoming vaccines are filters over states', () {
      final ledger = MinimalSaludLedger();
      ledger.addMedication(
        ActiveMedication(
          id: MedicationId('m-active'),
          petId: PetId('a'),
          name: 'Gabapentin',
          doseText: '50mg',
          status: MedicationStatus.active,
        ),
      );
      ledger.addMedication(
        ActiveMedication(
          id: MedicationId('m-done'),
          petId: PetId('a'),
          name: 'Old antibiotic',
          doseText: '1 tab',
          status: MedicationStatus.completed,
          endedAt: DateTime.utc(2026, 11, 1),
        ),
      );
      ledger.addMedication(
        ActiveMedication(
          id: MedicationId('m-susp'),
          petId: PetId('a'),
          name: 'Paused med',
          doseText: '2mg',
          status: MedicationStatus.suspended,
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v-sched'),
          petId: PetId('a'),
          name: 'FVRCP',
          dueAt: DateTime.utc(2027, 3, 1),
          status: VaccineStatus.scheduled,
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v-applied'),
          petId: PetId('a'),
          name: 'Rabies',
          dueAt: DateTime.utc(2026, 1, 1),
          status: VaccineStatus.applied,
          appliedAt: DateTime.utc(2026, 1, 2),
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v-skip'),
          petId: PetId('a'),
          name: 'Optional',
          dueAt: DateTime.utc(2026, 6, 1),
          status: VaccineStatus.skipped,
        ),
      );

      expect(ledger.activeMedications(PetId('a')).map((m) => m.id.value), [
        'm-active',
      ]);
      expect(ledger.upcomingVaccines(PetId('a')).map((v) => v.id.value), [
        'v-sched',
      ]);
      expect(ledger.medicationHistory(PetId('a')).length, 3);
      expect(ledger.vaccineHistory(PetId('a')).length, 3);
    });

    test('[REQ-CAL-001] complete/cancel CalendarEvent still never hard-deletes Salud', () {
      final ledger = MinimalSaludLedger();
      ledger.addMedication(
        ActiveMedication(
          id: MedicationId('m1'),
          petId: PetId('a'),
          name: 'Med',
          doseText: '1',
          status: MedicationStatus.active,
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v1'),
          petId: PetId('a'),
          name: 'Vac',
          dueAt: DateTime.utc(2027, 1, 1),
          status: VaccineStatus.scheduled,
        ),
      );
      final cal = CalendarBook(salud: ledger);
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e1'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.medication,
          title: 'Give med',
          startsAt: DateTime.utc(2026, 12, 12),
          status: CalendarEventStatus.pending,
          linkedMedicationId: MedicationId('m1'),
        ),
      );
      cal.complete(CalendarEventId('e1'));
      cal.cancel(CalendarEventId('e1'));
      expect(ledger.medicationHistory(PetId('a')).length, 1);
      expect(ledger.vaccineHistory(PetId('a')).length, 1);
    });

    test('[REQ-SAL-006] diagnose and changeTreatment still throw', () {
      final ledger = MinimalSaludLedger();
      expect(
        () => ledger.diagnose(petId: PetId('a'), diagnosis: 'flu'),
        throwsA(isA<SaludGuardrailException>()),
      );
      expect(
        () => ledger.changeTreatment(
          petId: PetId('a'),
          medicationId: MedicationId('m1'),
          newDose: '200mg',
        ),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
