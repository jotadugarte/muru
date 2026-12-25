import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-001 — minimal Salud records only (PP-9=A+B)
void main() {
  group('MinimalSalud [REQ-SAL-001]', () {
    test('[REQ-SAL-001] lists active meds and upcoming vaccines per pet', () {
      final ledger = MinimalSaludLedger();
      ledger.addMedication(
        ActiveMedication(
          id: MedicationId('m1'),
          petId: PetId('a'),
          name: 'Gabapentin',
          doseText: '50mg',
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v1'),
          petId: PetId('a'),
          name: 'FVRCP',
          dueAt: DateTime.utc(2027, 3, 1),
        ),
      );
      ledger.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v2'),
          petId: PetId('b'),
          name: 'Rabies',
          dueAt: DateTime.utc(2027, 4, 1),
        ),
      );
      expect(ledger.activeMedications(PetId('a')).single.name, 'Gabapentin');
      expect(ledger.upcomingVaccines(PetId('a')).single.name, 'FVRCP');
      expect(ledger.upcomingVaccines(PetId('b')).length, 1);
    });

    test('[REQ-SAL-006] refuses diagnose and treatment-change operations', () {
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
