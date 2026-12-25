import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-CAL-003 — Google/Apple create+update only
void main() {
  group('External calendar push [REQ-CAL-003]', () {
    test('[REQ-CAL-003] create then update stores external ids; never deletes', () async {
      final google = InMemoryExternalCalendar(ExternalCalendarProvider.google);
      final apple = InMemoryExternalCalendar(ExternalCalendarProvider.apple);
      final service = ExternalCalendarPushService(google: google, apple: apple);
      final book = CalendarBook();
      var event = CalendarEvent(
        id: CalendarEventId('e1'),
        householdId: HouseholdId('h1'),
        petId: PetId('a'),
        kind: EventKind.vet,
        title: 'Checkup',
        startsAt: DateTime.utc(2026, 12, 20),
        status: CalendarEventStatus.pending,
      );
      book.add(event);

      event = await service.pushCreateOrUpdate(event);
      expect(event.externalGoogleId, isNotNull);
      expect(event.externalAppleId, isNotNull);
      expect(google.created, isNotEmpty);
      expect(apple.created, isNotEmpty);

      final updated = event.copyWith(status: CalendarEventStatus.pending);
      final after = await service.pushCreateOrUpdate(
        CalendarEvent(
          id: updated.id,
          householdId: updated.householdId,
          petId: updated.petId,
          kind: updated.kind,
          title: 'Checkup (moved)',
          startsAt: updated.startsAt,
          status: updated.status,
          externalGoogleId: event.externalGoogleId,
          externalAppleId: event.externalAppleId,
        ),
      );
      expect(google.updated.containsKey(after.externalGoogleId), isTrue);
      expect(google.deleted, isEmpty);
      expect(apple.deleted, isEmpty);

      await service.completeInAppOnly(book, CalendarEventId('e1'));
      expect(book.get(CalendarEventId('e1'))!.status, CalendarEventStatus.done);
      expect(google.deleted, isEmpty);
    });

    test('[REQ-CAL-001] denied permission keeps in-app calendar working', () async {
      final google = InMemoryExternalCalendar(
        ExternalCalendarProvider.google,
        permission: CalendarPermission.denied,
      );
      final apple = InMemoryExternalCalendar(
        ExternalCalendarProvider.apple,
        permission: CalendarPermission.denied,
      );
      final service = ExternalCalendarPushService(google: google, apple: apple);
      final book = CalendarBook();
      var event = CalendarEvent(
        id: CalendarEventId('e2'),
        householdId: HouseholdId('h1'),
        petId: null,
        kind: EventKind.generic,
        title: 'Clean',
        startsAt: DateTime.utc(2026, 12, 21),
        status: CalendarEventStatus.pending,
      );
      book.add(event);
      event = await service.pushCreateOrUpdate(event);
      expect(event.externalGoogleId, isNull);
      expect(book.contains(CalendarEventId('e2')), isTrue);
    });

    test('[REQ-CAL-003] inbound external delete does not alter Müru', () {
      final google = InMemoryExternalCalendar(ExternalCalendarProvider.google);
      final apple = InMemoryExternalCalendar(ExternalCalendarProvider.apple);
      final service = ExternalCalendarPushService(google: google, apple: apple);
      final book = CalendarBook();
      book.add(
        CalendarEvent(
          id: CalendarEventId('e3'),
          householdId: HouseholdId('h1'),
          petId: PetId('a'),
          kind: EventKind.birthday,
          title: 'Bday',
          startsAt: DateTime.utc(2027, 1, 1),
          status: CalendarEventStatus.pending,
          externalGoogleId: 'g-9',
        ),
      );
      service.onExternalInboundDelete(
        provider: ExternalCalendarProvider.google,
        externalId: 'g-9',
        book: book,
      );
      expect(book.contains(CalendarEventId('e3')), isTrue);
      expect(book.get(CalendarEventId('e3'))!.status, CalendarEventStatus.pending);
    });
  });
}
