import 'exceptions.dart';
import 'value_objects.dart';

enum FeedingOutcome { ateAll, leftSome, didNotEat }

class FeedingScheduleId {
  FeedingScheduleId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('FeedingScheduleId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is FeedingScheduleId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class PortionAmount {
  PortionAmount({required this.value, required this.unit}) {
    if (value <= 0) throw ArgumentError('portion value > 0');
    if (unit.trim().isEmpty) throw ArgumentError('unit required');
  }
  final num value;
  final String unit;
}

class FeedingSchedule {
  FeedingSchedule({
    required this.id,
    required this.petId,
    required this.label,
    required this.portion,
  });
  final FeedingScheduleId id;
  final PetId petId;
  final String label;
  final PortionAmount portion;
}

class FeedingLog {
  FeedingLog({
    required this.scheduleId,
    required this.petId,
    required this.outcome,
    required this.completedBy,
    required this.at,
    this.note,
  });
  final FeedingScheduleId scheduleId;
  final PetId petId;
  final FeedingOutcome outcome;
  final ParticipantId completedBy;
  final DateTime at;
  final String? note;
}

/// Pet-scoped feeding schedules and completion logs. REQ-FEED-001
class FeedingBook {
  final Map<String, FeedingSchedule> _schedules = {};
  final Map<String, List<FeedingLog>> _logs = {};
  static const int _maxSchedules = 5000;
  static const int _maxLogsPerSchedule = 10000;

  void addSchedule(FeedingSchedule schedule) {
    assert(_schedules.length < _maxSchedules, 'pre: schedules bounded');
    _schedules[schedule.id.value] = schedule;
    _logs.putIfAbsent(schedule.id.value, () => <FeedingLog>[]);
    assert(_schedules.containsKey(schedule.id.value), 'post: schedule added');
  }

  List<FeedingSchedule> schedulesFor(PetId petId) {
    return _schedules.values.where((s) => s.petId == petId).toList();
  }

  void complete({
    required FeedingScheduleId scheduleId,
    required PetId petId,
    required FeedingOutcome outcome,
    required ParticipantId completedBy,
    required DateTime at,
    String? note,
  }) {
    final schedule = _schedules[scheduleId.value];
    if (schedule == null) throw ArgumentError('Schedule not found');
    if (schedule.petId.value != petId.value) {
      throw FeedingPetMismatchException();
    }
    final list = _logs[scheduleId.value]!;
    assert(list.length < _maxLogsPerSchedule, 'pre: logs bounded');
    list.add(
      FeedingLog(
        scheduleId: scheduleId,
        petId: petId,
        outcome: outcome,
        completedBy: completedBy,
        at: at,
        note: note,
      ),
    );
    assert(isCompleted(scheduleId), 'post: completed');
  }

  bool isCompleted(FeedingScheduleId scheduleId) {
    final list = _logs[scheduleId.value];
    return list != null && list.isNotEmpty;
  }

  FeedingLog? latestLog(FeedingScheduleId scheduleId) {
    final list = _logs[scheduleId.value];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }
}
