import 'calendar_event.dart';
import 'value_objects.dart';

enum ExternalCalendarProvider { google, apple }

enum CalendarPermission { granted, denied }

/// Port for one-way Müru → Google/Apple create+update (PP-1=B, PP-8=A). REQ-CAL-003
abstract class ExternalCalendarPort {
  ExternalCalendarProvider get provider;
  Future<CalendarPermission> requestPermission();
  Future<String?> createEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event, {required String externalId});
  Future<void> deleteEvent(String externalId);
}

class InMemoryExternalCalendar implements ExternalCalendarPort {
  InMemoryExternalCalendar(this.provider, {this.permission = CalendarPermission.granted});

  @override
  final ExternalCalendarProvider provider;
  CalendarPermission permission;
  final Map<String, CalendarEvent> created = {};
  final Map<String, CalendarEvent> updated = {};
  final List<String> deleted = [];
  int _seq = 0;

  @override
  Future<CalendarPermission> requestPermission() async => permission;

  @override
  Future<String?> createEvent(CalendarEvent event) async {
    if (permission == CalendarPermission.denied) return null;
    final id = '${provider.name}-${++_seq}';
    created[id] = event;
    return id;
  }

  @override
  Future<void> updateEvent(CalendarEvent event, {required String externalId}) async {
    if (permission == CalendarPermission.denied) return;
    updated[externalId] = event;
  }

  @override
  Future<void> deleteEvent(String externalId) async {
    // PP-1=B / PP-8=A: product must not call this for Müru deletes.
    deleted.add(externalId);
  }
}

/// Orchestrates push-out create/update only; never delete push; inbound deletes ignored.
class ExternalCalendarPushService {
  ExternalCalendarPushService({
    required this.google,
    required this.apple,
  });

  final ExternalCalendarPort google;
  final ExternalCalendarPort apple;
  static const int _maxEvents = 5000;

  Future<CalendarEvent> pushCreateOrUpdate(CalendarEvent event) async {
    assert(_maxEvents > 0, 'pre: bound');
    var next = event;
    next = await _pushOne(next, google, existing: event.externalGoogleId);
    next = await _pushOne(next, apple, existing: event.externalAppleId);
    return next;
  }

  /// Explicitly does nothing for external inbound deletes (inbound_delete=no).
  void onExternalInboundDelete({
    required ExternalCalendarProvider provider,
    required String externalId,
    required CalendarBook book,
  }) {
    assert(externalId.isNotEmpty, 'pre: externalId');
    // Leave Müru CalendarBook unchanged.
  }

  /// Prefer complete/cancel; never call provider.deleteEvent.
  Future<void> completeInAppOnly(CalendarBook book, CalendarEventId id) async {
    book.complete(id);
  }

  Future<CalendarEvent> _pushOne(
    CalendarEvent event,
    ExternalCalendarPort port, {
    required String? existing,
  }) async {
    final permission = await port.requestPermission();
    if (permission == CalendarPermission.denied) {
      return event; // in-app continues
    }
    if (existing == null || existing.isEmpty) {
      final createdId = await port.createEvent(event);
      if (createdId == null) return event;
      if (port.provider == ExternalCalendarProvider.google) {
        return event.copyWith(externalGoogleId: createdId);
      }
      return event.copyWith(externalAppleId: createdId);
    }
    await port.updateEvent(event, externalId: existing);
    return event;
  }
}
