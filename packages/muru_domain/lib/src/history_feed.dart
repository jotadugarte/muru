import 'calendar_event.dart';
import 'care_task.dart';
import 'clinical_note.dart';
import 'expense.dart';
import 'external_service.dart';
import 'feeding.dart';
import 'incident.dart';
import 'value_objects.dart';

/// Source kind for History entries. REQ-HIST-001 / REQ-HIST-002
enum HistorySourceKind {
  feedingCompletion('feeding_completion'),
  incident('incident'),
  calendarCompletion('calendar_completion'),
  careTaskCompletion('care_task_completion'),
  expense('expense'),
  serviceAppointment('service_appointment'),
  clinicalNote('clinical_note');

  const HistorySourceKind(this.wire);
  final String wire;
}

/// Branded History entry id. REQ-HIST-001
class HouseholdHistoryEntryId {
  HouseholdHistoryEntryId(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('HouseholdHistoryEntryId required');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is HouseholdHistoryEntryId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Cross-cutting read-only History row. HF-3=A / REQ-HIST-001
class HouseholdHistoryEntry {
  HouseholdHistoryEntry({
    required this.id,
    required this.sourceKind,
    required this.occurredAt,
    required this.author,
    required this.summary,
    this.petId,
    this.notes,
    this.sourceId,
  });

  final HouseholdHistoryEntryId id;
  final HistorySourceKind sourceKind;
  final DateTime occurredAt;
  final ParticipantId author;
  final String summary;
  final PetId? petId;
  final String? notes;
  final String? sourceId;
}

/// Navigation hooks — not feed dumps. HF-FC-10 / REQ-HIST-002
class HistoryClinicalShortcuts {
  const HistoryClinicalShortcuts();

  String get weightRoute => 'salud/weight';
  String get labsRoute => 'salud/labs';
}

/// Aggregates household activity into a read-only feed. REQ-HIST-001/002
///
/// Does not mutate source books. Calendar completions use [calendarActor]
/// because CalendarEvent has no completion author field (Done slice untouched).
class HouseholdHistoryFeed {
  HouseholdHistoryFeed({
    this.feedingLogs = const [],
    this.incidents = const [],
    this.completedCalendar = const [],
    this.careTaskCompletions = const [],
    this.expenses = const [],
    this.appointments = const [],
    this.clinicalNotes = const [],
    ParticipantId? calendarActor,
  }) : calendarActor = calendarActor ?? ParticipantId('household');

  final List<FeedingLog> feedingLogs;
  final List<Incident> incidents;
  final List<CalendarEvent> completedCalendar;
  final List<CareTaskCompletion> careTaskCompletions;
  final List<Expense> expenses;
  final List<ServiceAppointment> appointments;
  final List<ClinicalNote> clinicalNotes;
  final ParticipantId calendarActor;

  static const int _maxScan = 5000;

  /// Default day-to-day feed (excludes bulk Salud / clinical notes).
  List<HouseholdHistoryEntry> dayToDay() {
    final rows = <HouseholdHistoryEntry>[];
    _addFeeding(rows);
    _addIncidents(rows);
    _addCalendar(rows);
    _addCareTasks(rows);
    _addExpenses(rows);
    _addAppointments(rows);
    rows.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return List.unmodifiable(rows);
  }

  /// Opt-in clinical filter: ClinicalNote notes only. REQ-HIST-002
  List<HouseholdHistoryEntry> clinicalNotesOnly() {
    final rows = <HouseholdHistoryEntry>[];
    var n = 0;
    for (final note in clinicalNotes) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('clin-${note.id.value}'),
          sourceKind: HistorySourceKind.clinicalNote,
          occurredAt: note.recordedAt,
          author: note.author,
          summary: note.label.wire,
          petId: note.petId,
          notes: note.body,
          sourceId: note.id.value,
        ),
      );
    }
    rows.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return List.unmodifiable(rows);
  }

  void _addFeeding(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final log in feedingLogs) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('feed-${log.scheduleId.value}-${log.at.toIso8601String()}'),
          sourceKind: HistorySourceKind.feedingCompletion,
          occurredAt: log.at,
          author: log.completedBy,
          summary: log.outcome.name,
          petId: log.petId,
          notes: log.note,
          sourceId: log.scheduleId.value,
        ),
      );
    }
  }

  void _addIncidents(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final incident in incidents) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('inc-${incident.id.value}'),
          sourceKind: HistorySourceKind.incident,
          occurredAt: incident.occurredAt,
          author: incident.author,
          summary: incident.kind.wire,
          petId: incident.petId,
          notes: incident.note?.value,
          sourceId: incident.id.value,
        ),
      );
    }
  }

  void _addCalendar(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final event in completedCalendar) {
      if (n >= _maxScan) break;
      if (event.status != CalendarEventStatus.done) continue;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('cal-${event.id.value}'),
          sourceKind: HistorySourceKind.calendarCompletion,
          occurredAt: event.startsAt,
          author: calendarActor,
          summary: event.title,
          petId: event.petId,
          sourceId: event.id.value,
        ),
      );
    }
  }

  void _addCareTasks(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final entry in careTaskCompletions) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('care-${entry.id.value}'),
          sourceKind: HistorySourceKind.careTaskCompletion,
          occurredAt: entry.at,
          author: entry.completedBy,
          summary: entry.taskId.value,
          petId: entry.petId,
          notes: entry.note,
          sourceId: entry.id.value,
        ),
      );
    }
  }

  void _addExpenses(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final expense in expenses) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('exp-${expense.id.value}'),
          sourceKind: HistorySourceKind.expense,
          occurredAt: expense.occurredAt,
          author: expense.recordedBy,
          summary: expense.category.code,
          petId: expense.petId,
          notes: expense.note,
          sourceId: expense.id.value,
        ),
      );
    }
  }

  void _addAppointments(List<HouseholdHistoryEntry> rows) {
    var n = 0;
    for (final appt in appointments) {
      if (n >= _maxScan) break;
      n++;
      rows.add(
        HouseholdHistoryEntry(
          id: HouseholdHistoryEntryId('svc-${appt.id.value}'),
          sourceKind: HistorySourceKind.serviceAppointment,
          occurredAt: appt.at,
          author: appt.recordedBy,
          summary: appt.notes ?? 'appointment',
          petId: appt.petId,
          notes: appt.notes,
          sourceId: appt.id.value,
        ),
      );
    }
  }
}
