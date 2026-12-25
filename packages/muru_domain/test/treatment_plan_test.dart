import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-SAL-006 — treatment plans + calendar links
void main() {
  group('TreatmentPlanRecord [REQ-SAL-006]', () {
    test('[REQ-SAL-006] stores plan; completing linked event does not mutate plan', () {
      final cal = CalendarBook();
      final plans = TreatmentPlanBook(calendar: cal);
      final plan = TreatmentPlanRecord(
        id: TreatmentPlanId('tp1'),
        petId: PetId('a'),
        name: 'Otitis course',
        instructions: '1 drop BID x 7d',
        startsAt: DateTime.utc(2026, 12, 1),
        status: TreatmentPlanStatus.active,
      );
      plans.add(plan);
      cal.add(
        CalendarEvent(
          id: CalendarEventId('e1'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.medication,
          title: 'Give drops',
          startsAt: DateTime.utc(2026, 12, 2),
          status: CalendarEventStatus.pending,
          linkedTreatmentPlanId: TreatmentPlanId('tp1'),
        ),
      );
      plans.linkEvent(
        planId: TreatmentPlanId('tp1'),
        eventId: CalendarEventId('e1'),
      );
      final before = plans.get(TreatmentPlanId('tp1'))!;
      cal.complete(CalendarEventId('e1'));
      plans.onCalendarCompletedOrCancelled(CalendarEventId('e1'));
      cal.cancel(CalendarEventId('e1'));
      plans.onCalendarCompletedOrCancelled(CalendarEventId('e1'));
      final after = plans.get(TreatmentPlanId('tp1'))!;
      expect(after.instructions, before.instructions);
      expect(after.status, TreatmentPlanStatus.active);
      expect(after.name, before.name);
      expect(plans.linkedEvents(TreatmentPlanId('tp1')).length, 1);
    });

    test('[REQ-SAL-006] refuses auto dose/instruction adjustment', () {
      final plans = TreatmentPlanBook();
      plans.add(
        TreatmentPlanRecord(
          id: TreatmentPlanId('tp1'),
          petId: PetId('a'),
          name: 'Plan',
          instructions: 'as written',
          startsAt: DateTime.utc(2026, 12, 1),
          status: TreatmentPlanStatus.active,
        ),
      );
      expect(
        () => plans.autoAdjustDose(
          planId: TreatmentPlanId('tp1'),
          newInstructions: 'double dose',
        ),
        throwsA(isA<SaludGuardrailException>()),
      );
    });
  });
}
