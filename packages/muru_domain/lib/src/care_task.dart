import 'exceptions.dart';
import 'pet_profile.dart';
import 'salud_write_gate.dart';
import 'value_objects.dart';

/// REQ-CARE-001 — branded CareTask id.
class CareTaskId {
  CareTaskId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('CareTaskId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is CareTaskId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Optional schedule hint (never required). HF-FC-5=A / REQ-CARE-001
class CareTaskScheduleHint {
  CareTaskScheduleHint(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('CareTaskScheduleHint required when present');
    }
  }
  final String value;
}

/// Pet-scoped care/cleaning item. HF-2=A / REQ-CARE-001
class CareTask {
  CareTask({
    required this.id,
    required this.petId,
    required this.title,
    this.scheduleHint,
  }) {
    if (title.trim().isEmpty) throw ArgumentError('CareTask title required');
  }

  final CareTaskId id;
  final PetId petId;
  final String title;
  final CareTaskScheduleHint? scheduleHint;
}

/// Branded completion id. REQ-CARE-001
class CareTaskCompletionId {
  CareTaskCompletionId(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('CareTaskCompletionId required');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is CareTaskCompletionId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Completion attributed to a Participante. REQ-CARE-001
class CareTaskCompletion {
  CareTaskCompletion({
    required this.id,
    required this.taskId,
    required this.petId,
    required this.completedBy,
    required this.at,
    this.note,
  }) {
    assert(completedBy.value.isNotEmpty, 'pre: completedBy Participante');
  }

  final CareTaskCompletionId id;
  final CareTaskId taskId;
  final PetId petId;
  final ParticipantId completedBy;
  final DateTime at;
  final String? note;
}

/// Optional suggestion chips — never required. HF-FC-5=A
class CareTaskSuggestionChips {
  const CareTaskSuggestionChips();

  static const List<String> defaults = [
    'brush',
    'clean_bowl',
    'walk',
    'nails',
  ];

  bool isRequired(String chip) => false;

  bool isKnown(String chip) => defaults.contains(chip);
}

/// In-memory CareTask aggregate. REQ-CARE-001 / REQ-CARE-002
class CareTaskBook {
  final Map<String, CareTask> _tasks = {};
  final Map<String, List<CareTaskCompletion>> _completions = {};
  static const int _maxTasks = 5000;
  static const int _maxCompletionsPerTask = 10000;

  List<CareTask> forPet(PetId petId) =>
      _tasks.values.where((t) => t.petId == petId).toList();

  CareTask? get(CareTaskId id) => _tasks[id.value];

  List<CareTaskCompletion> completionsFor(CareTaskId id) =>
      List.unmodifiable(_completions[id.value] ?? const []);

  void add(CareTask task) {
    assert(_tasks.length < _maxTasks, 'pre: tasks bounded');
    _tasks[task.id.value] = task;
    _completions.putIfAbsent(task.id.value, () => <CareTaskCompletion>[]);
    assert(_tasks.containsKey(task.id.value), 'post: task added');
  }

  void complete({
    required CareTaskId taskId,
    required PetId petId,
    required ParticipantId completedBy,
    required DateTime at,
    String? note,
    CareTaskCompletionId? completionId,
  }) {
    final task = _tasks[taskId.value];
    if (task == null) throw ArgumentError('CareTask not found');
    if (task.petId.value != petId.value) {
      throw CareTaskPetMismatchException();
    }
    final list = _completions[taskId.value]!;
    assert(list.length < _maxCompletionsPerTask, 'pre: completions bounded');
    list.add(
      CareTaskCompletion(
        id: completionId ??
            CareTaskCompletionId('c-${taskId.value}-${list.length}'),
        taskId: taskId,
        petId: petId,
        completedBy: completedBy,
        at: at,
        note: note,
      ),
    );
    assert(isCompleted(taskId), 'post: completed');
  }

  bool isCompleted(CareTaskId taskId) {
    final list = _completions[taskId.value];
    return list != null && list.isNotEmpty;
  }

  CareTaskCompletion? latestCompletion(CareTaskId taskId) {
    final list = _completions[taskId.value];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }

  List<CareTaskCompletion> allCompletions() {
    final rows = <CareTaskCompletion>[];
    var n = 0;
    for (final list in _completions.values) {
      for (final row in list) {
        if (n >= _maxTasks) break;
        n++;
        rows.add(row);
      }
    }
    return List.unmodifiable(rows);
  }

  void delete(CareTaskId id) {
    _tasks.remove(id.value);
    _completions.remove(id.value);
    assert(!_tasks.containsKey(id.value), 'post: deleted');
  }
}

/// HF-6=A / REQ-CARE-002 — archive blocks CareTask writes.
class CareTaskWriteGate {
  CareTaskWriteGate({required this.roster});
  final PetRoster roster;

  void assertWritable({
    required PetId petId,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: actor Participante');
    if (roster.isArchived(petId)) {
      throw ArchivedPetHogarWriteException();
    }
  }

  bool canRead({required PetId petId}) {
    assert(roster.contains(petId), 'pre: pet known');
    return true;
  }
}

/// Reuses Salud gate semantics for any Hogar pet-targeted write. REQ-CARE-002
class HogarWriteGate {
  HogarWriteGate({required this.roster})
      : _salud = SaludWriteGate(roster: roster);
  final PetRoster roster;
  final SaludWriteGate _salud;

  void assertWritable({
    required PetId petId,
    required ParticipantId actor,
  }) {
    try {
      _salud.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      throw ArchivedPetHogarWriteException();
    }
  }
}
