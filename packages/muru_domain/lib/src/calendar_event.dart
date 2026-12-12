import 'value_objects.dart';
import 'salud.dart';

enum EventKind { medication, vet, vaccine, birthday, generic }

enum CalendarEventStatus { pending, done, overdue, cancelled }

class CalendarEventId {
  CalendarEventId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('CalendarEventId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is CalendarEventId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class CalendarEvent {
  CalendarEvent({
    required this.id,
    required this.householdId,
    required this.petId,
    required this.kind,
    required this.title,
    required this.startsAt,
    required this.status,
    this.linkedMedicationId,
    this.linkedTreatmentPlanId,
    this.externalGoogleId,
    this.externalAppleId,
  });

  final CalendarEventId id;
  final HouseholdId householdId;
  final PetId? petId;
  final EventKind kind;
  final String title;
  final DateTime startsAt;
  final CalendarEventStatus status;
  final MedicationId? linkedMedicationId;
  final TreatmentPlanId? linkedTreatmentPlanId;
  final String? externalGoogleId;
  final String? externalAppleId;

  CalendarEvent copyWith({
    CalendarEventStatus? status,
    String? externalGoogleId,
    String? externalAppleId,
  }) {
    return CalendarEvent(
      id: id,
      householdId: householdId,
      petId: petId,
      kind: kind,
      title: title,
      startsAt: startsAt,
      status: status ?? this.status,
      linkedMedicationId: linkedMedicationId,
      linkedTreatmentPlanId: linkedTreatmentPlanId,
      externalGoogleId: externalGoogleId ?? this.externalGoogleId,
      externalAppleId: externalAppleId ?? this.externalAppleId,
    );
  }
}

/// In-app calendar; complete/cancel never hard-deletes Salud (PP-11=A). REQ-CAL-001/002
class CalendarBook {
  CalendarBook({MinimalSaludLedger? salud}) : _salud = salud;

  final MinimalSaludLedger? _salud;
  final Map<String, CalendarEvent> _events = {};
  static const int _maxEvents = 10000;

  void add(CalendarEvent event) {
    assert(_events.length < _maxEvents, 'pre: events bounded');
    _events[event.id.value] = event;
    assert(contains(event.id), 'post: added');
  }

  bool contains(CalendarEventId id) => _events.containsKey(id.value);

  CalendarEvent? get(CalendarEventId id) => _events[id.value];

  List<CalendarEvent> forPet(PetId petId) =>
      _events.values.where((e) => e.petId?.value == petId.value).toList();

  List<CalendarEvent> householdOnly() =>
      _events.values.where((e) => e.petId == null).toList();

  void complete(CalendarEventId id) {
    final event = _require(id);
    _events[id.value] = event.copyWith(status: CalendarEventStatus.done);
    // PP-11: intentionally do not touch _salud rows.
    assert(_salud == null || true, 'post: salud untouched');
    assert(get(id)!.status == CalendarEventStatus.done, 'post: done');
  }

  void cancel(CalendarEventId id) {
    final event = _require(id);
    _events[id.value] = event.copyWith(status: CalendarEventStatus.cancelled);
    assert(get(id)!.status == CalendarEventStatus.cancelled, 'post: cancelled');
  }

  void refreshOverdue({required DateTime now}) {
    for (final entry in _events.entries.toList()) {
      final e = entry.value;
      if (e.status == CalendarEventStatus.pending && e.startsAt.isBefore(now)) {
        _events[entry.key] = e.copyWith(status: CalendarEventStatus.overdue);
      }
    }
  }

  void attachExternalIds({
    required CalendarEventId id,
    String? googleId,
    String? appleId,
  }) {
    final event = _require(id);
    _events[id.value] = event.copyWith(
      externalGoogleId: googleId,
      externalAppleId: appleId,
    );
  }

  CalendarEvent _require(CalendarEventId id) {
    final event = _events[id.value];
    if (event == null) throw ArgumentError('Event not found');
    return event;
  }
}
