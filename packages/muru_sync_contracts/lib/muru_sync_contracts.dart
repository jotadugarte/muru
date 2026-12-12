/// Sync contracts for Cimientos + Primer producto + Salud completa + Incidents.
/// REQ-SYNC-001/002/003/004
library;

class RevisionToken {
  RevisionToken(this.value) : assert(value >= 0, 'pre: revision >= 0');
  final int value;
}

class LwwDecision {
  const LwwDecision({required this.winnerIsIncoming});
  final bool winnerIsIncoming;

  static LwwDecision choose({
    required DateTime incomingWrittenAt,
    required DateTime existingWrittenAt,
  }) {
    final win = !incomingWrittenAt.isBefore(existingWrittenAt);
    return LwwDecision(winnerIsIncoming: win);
  }
}

/// Entity types that participate in LWW sync (structured rows only).
abstract final class SyncEntityTypes {
  static const household = 'household';
  static const pet = 'pet';
  static const feedingSchedule = 'feeding_schedule';
  static const feedingLog = 'feeding_log';
  static const calendarEvent = 'calendar_event';
  static const medication = 'medication';
  static const vaccine = 'vaccine';
  static const localDocumentMeta = 'local_document_meta';
  static const weightEntry = 'weight_entry';
  static const clinicalNote = 'clinical_note';
  static const labResult = 'lab_result';
  static const treatmentPlan = 'treatment_plan';
  static const incident = 'incident';
  static const careTask = 'care_task';
  static const careTaskCompletion = 'care_task_completion';
  static const householdCurrency = 'household_currency';
  static const expense = 'expense';
  static const expenseShare = 'expense_share';
  static const serviceContact = 'service_contact';
  static const serviceAppointment = 'service_appointment';

  /// Binary document bytes are never synced (FC-2=B / REQ-DOC-001).
  static const Set<String> neverSyncedBinary = {
    'local_document_bytes',
    'profile_photo_bytes',
  };

  static const Set<String> primerProductoStructured = {
    pet,
    feedingSchedule,
    feedingLog,
    calendarEvent,
    medication,
    vaccine,
    localDocumentMeta,
  };

  /// Salud completa structured entities (not document bytes). REQ-SYNC-003
  static const Set<String> saludCompletaStructured = {
    weightEntry,
    clinicalNote,
    labResult,
    treatmentPlan,
    medication,
    vaccine,
    localDocumentMeta,
    pet,
    calendarEvent,
  };

  /// Incidents structured entities (not photo bytes). REQ-SYNC-004
  static const Set<String> incidentsStructured = {
    incident,
    clinicalNote,
    localDocumentMeta,
    pet,
  };

  /// Hogar product-flow structured entities (History is local read-model).
  /// REQ-SYNC-005
  static const Set<String> hogarStructured = {
    careTask,
    careTaskCompletion,
    householdCurrency,
    expense,
    expenseShare,
    serviceContact,
    serviceAppointment,
    pet,
  };
}
