import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-CAL-001, REQ-CAL-002 — calendar kinds + PP-11 vs MinimalSalud
void main() {
  group('CalendarEvent [REQ-CAL-001]', () {
    test('[REQ-CAL-001] supports per-pet and household-only with rich kinds', () {
      final cal = CalendarBook();
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e1'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.medication,
          title: 'Antibiotic',
          startsAt: DateTime.utc(2026, 12, 12, 9),
          status: CalendarEventStatus.pending,
        ),
      );
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e2'),
          householdId: HouseholdId('h1'),
          petId: null,
          kind: EventKind.birthday,
          title: 'Household party',
          startsAt: DateTime.utc(2026, 12, 20),
          status: CalendarEventStatus.pending,
        ),
      );
      expect(cal.forPet(PetId('a')).length, 1);
      expect(cal.householdOnly().length, 1);
      expect(EventKind.values.map((e) => e.name).toSet(), containsAll([
        'medication',
        'vet',
        'vaccine',
        'birthday',
        'generic',
      ]));
    });

    test('[REQ-CAL-001] complete and cancel never remove the event row', () {
      final cal = CalendarBook();
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e1'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.vet,
          title: 'Checkup',
          startsAt: DateTime.utc(2026, 12, 15),
          status: CalendarEventStatus.pending,
        ),
      );
      cal.complete(CalendarEventId('e1'));
      expect(cal.get(CalendarEventId('e1'))!.status, CalendarEventStatus.done);
      cal.cancel(CalendarEventId('e1'));
      expect(cal.get(CalendarEventId('e1'))!.status, CalendarEventStatus.cancelled);
      expect(cal.contains(CalendarEventId('e1')), isTrue);
    });

    test('[REQ-CAL-001] marks overdue when past due and still pending', () {
      final cal = CalendarBook();
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e1'),
          householdId: HouseholdId('h1'),
          petId: null,
          kind: EventKind.generic,
          title: 'Clean bowls',
          startsAt: DateTime.utc(2026, 1, 1),
          status: CalendarEventStatus.pending,
        ),
      );
      cal.refreshOverdue(now: DateTime.utc(2026, 12, 11));
      expect(cal.get(CalendarEventId('e1'))!.status, CalendarEventStatus.overdue);
    });
  });

  group('PP-11 calendar vs MinimalSalud [REQ-CAL-002]', () {
    test('[REQ-CAL-002] complete/cancel calendar never hard-deletes Salud rows', () {
      final salud = MinimalSaludLedger();
      salud.addMedication(
        ActiveMedication(
          id: MedicationId('m1'),
          petId: PetId('a'),
          name: 'Antibiotic',
          doseText: '1 tab',
        ),
      );
      salud.addVaccine(
        VaccineRecord(
          id: VaccineRecordId('v1'),
          petId: PetId('a'),
          name: 'Rabies',
          dueAt: DateTime.utc(2027, 1, 1),
        ),
      );
      final cal = CalendarBook(salud: salud);
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e-med'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.medication,
          title: 'Give antibiotic',
          startsAt: DateTime.utc(2026, 12, 12),
          status: CalendarEventStatus.pending,
          linkedMedicationId: MedicationId('m1'),
        ),
      );
      cal.complete(CalendarEventId('e-med'));
      cal.cancel(CalendarEventId('e-med'));
      expect(salud.activeMedications(PetId('a')).length, 1);
      expect(salud.upcomingVaccines(PetId('a')).length, 1);
    });
  });
}
