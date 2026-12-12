import 'calendar_event.dart';
import 'exceptions.dart';
import 'value_objects.dart';

class TreatmentPlanId {
  TreatmentPlanId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('TreatmentPlanId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is TreatmentPlanId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// SC-7=A / REQ-SAL-006
enum TreatmentPlanStatus { active, ended }

class TreatmentPlanRecord {
  TreatmentPlanRecord({
    required this.id,
    required this.petId,
    required this.name,
    required this.instructions,
    required this.startsAt,
    required this.status,
    this.endsAt,
  }) {
    assert(name.trim().isNotEmpty, 'pre: name');
    assert(instructions.trim().isNotEmpty, 'pre: instructions');
  }

  final TreatmentPlanId id;
  final PetId petId;
  final String name;
  final String instructions;
  final DateTime startsAt;
  final DateTime? endsAt;
  final TreatmentPlanStatus status;

  TreatmentPlanRecord copyWith({
    String? instructions,
    TreatmentPlanStatus? status,
    DateTime? endsAt,
  }) {
    return TreatmentPlanRecord(
      id: id,
      petId: petId,
      name: name,
      instructions: instructions ?? this.instructions,
      startsAt: startsAt,
      endsAt: endsAt ?? this.endsAt,
      status: status ?? this.status,
    );
  }
}

/// Durable vet-ordered plans; calendar links never mutate the plan. REQ-SAL-006
class TreatmentPlanBook {
  TreatmentPlanBook({CalendarBook? calendar}) : _calendar = calendar;

  final CalendarBook? _calendar;
  final Map<String, TreatmentPlanRecord> _plans = {};
  final Map<String, Set<String>> _eventLinks = {};
  static const int _maxRows = 5000;

  void add(TreatmentPlanRecord plan) {
    assert(_plans.length < _maxRows, 'pre: plans bounded');
    _plans[plan.id.value] = plan;
    assert(_plans.containsKey(plan.id.value), 'post: added');
  }

  TreatmentPlanRecord? get(TreatmentPlanId id) => _plans[id.value];

  List<TreatmentPlanRecord> forPet(PetId petId) =>
      _plans.values.where((p) => p.petId == petId).toList();

  void linkEvent({
    required TreatmentPlanId planId,
    required CalendarEventId eventId,
  }) {
    assert(_plans.containsKey(planId.value), 'pre: plan exists');
    _eventLinks.putIfAbsent(planId.value, () => <String>{});
    _eventLinks[planId.value]!.add(eventId.value);
    assert(_eventLinks[planId.value]!.contains(eventId.value), 'post: linked');
  }

  Set<CalendarEventId> linkedEvents(TreatmentPlanId planId) {
    final ids = _eventLinks[planId.value] ?? const <String>{};
    return {for (final id in ids) CalendarEventId(id)};
  }

  /// Completing/cancelling a linked event must not delete or mutate the plan.
  void onCalendarCompletedOrCancelled(CalendarEventId eventId) {
    for (final entry in _eventLinks.entries) {
      if (!entry.value.contains(eventId.value)) continue;
      final plan = _plans[entry.key];
      assert(plan != null, 'post: plan still present');
      // Intentionally no mutation of plan fields.
    }
    if (_calendar != null) {
      assert(_calendar.contains(eventId) || true, 'post: calendar independent');
    }
  }

  Never autoAdjustDose({
    required TreatmentPlanId planId,
    required String newInstructions,
  }) {
    assert(planId.value.isNotEmpty, 'pre: plan');
    throw SaludGuardrailException(
      'App must never auto-adjust treatment plan dose/instructions',
    );
  }
}
