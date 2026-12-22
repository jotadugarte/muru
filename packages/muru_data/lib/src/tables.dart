import 'package:drift/drift.dart';

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get passwordHash => text().withDefault(const Constant(''))();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {email},
      ];
}

/// Caregiver password reset tokens. REQ-AUTH-003
class PasswordResetRows extends Table {
  TextColumn get token => text()();
  TextColumn get userId => text()();
  DateTimeColumn get expiresAt => dateTime()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {token};
}

class Households extends Table {
  TextColumn get id => text()();
  TextColumn get ownerUserId => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Participantes extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get userId => text()();
  TextColumn get role => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {userId},
      ];
}

class Pets extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get species => text()();
  TextColumn get name => text()();
  TextColumn get physique => text().withDefault(const Constant(''))();
  TextColumn get ageLabel => text().withDefault(const Constant(''))();
  TextColumn get personality => text().withDefault(const Constant(''))();
  TextColumn get likes => text().withDefault(const Constant(''))();
  TextColumn get fears => text().withDefault(const Constant(''))();
  TextColumn get treatsToysFood => text().withDefault(const Constant(''))();
  TextColumn get careInstructions => text().withDefault(const Constant(''))();
  TextColumn get medicalNotes => text().withDefault(const Constant(''))();
  TextColumn get photoPath => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get preferredWeightUnit =>
      text().withDefault(const Constant('kg'))();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class FeedingScheduleRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get label => text()();
  RealColumn get portionValue => real()();
  TextColumn get portionUnit => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class FeedingLogRows extends Table {
  TextColumn get id => text()();
  TextColumn get scheduleId => text()();
  TextColumn get petId => text()();
  TextColumn get outcome => text()();
  TextColumn get completedBy => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get at => dateTime()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class CalendarEventRows extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get petId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  DateTimeColumn get startsAt => dateTime()();
  TextColumn get status => text()();
  TextColumn get linkedMedicationId => text().nullable()();
  TextColumn get linkedTreatmentPlanId => text().nullable()();
  TextColumn get externalGoogleId => text().nullable()();
  TextColumn get externalAppleId => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Medications extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get name => text()();
  TextColumn get doseText => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Vaccines extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get name => text()();
  DateTimeColumn get dueAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  DateTimeColumn get appliedAt => dateTime().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class WeightEntryRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  RealColumn get value => real()();
  TextColumn get unit => text()();
  DateTimeColumn get recordedAt => dateTime()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ClinicalNoteRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get authorId => text()();
  TextColumn get label => text()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get linkedEventId => text().nullable()();
  TextColumn get linkedLabResultId => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LabResultRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get title => text()();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get clinic => text().nullable()();
  TextColumn get analytesJson => text()();
  TextColumn get attachmentId => text().nullable()();
  BoolColumn get attachmentMissing => boolean().withDefault(const Constant(false))();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class TreatmentPlanRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get name => text()();
  TextColumn get instructions => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  TextColumn get status => text()();
  TextColumn get linkedEventIdsJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalDocumentRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get mimeType => text()();
  TextColumn get path => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get kind => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tombstones so a deleted document meta row can sync. REQ-DOC-005 / schema 12
class DocumentMetaDeleteRows extends Table {
  TextColumn get id => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class InviteRows extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get code => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PlanCatalogCache extends Table {
  TextColumn get tier => text()();
  IntColumn get maxSeats => integer()();
  IntColumn get maxLocalDocumentBytes =>
      integer().withDefault(const Constant(5242880))();
  IntColumn get maxPets => integer().withDefault(const Constant(2))();
  TextColumn get featuresJson =>
      text().withDefault(const Constant('{}'))();
  IntColumn get maxFileSizeBytes =>
      integer().withDefault(const Constant(10485760))();
  IntColumn get uploadPaceFiles =>
      integer().withDefault(const Constant(20))();
  IntColumn get uploadPaceWindowMinutes =>
      integer().withDefault(const Constant(10))();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {tier};
}

class IncidentRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get authorId => text()();
  TextColumn get kind => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get severity => text().nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  TextColumn get durationText => text().nullable()();
  TextColumn get photoDocumentId => text().nullable()();
  TextColumn get clinicalNoteId => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hogar CareTask. REQ-CARE-001 / schemaVersion 7
class CareTaskRows extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get title => text()();
  TextColumn get scheduleHint => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class CareTaskCompletionRows extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()();
  TextColumn get petId => text()();
  TextColumn get completedBy => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class HouseholdCurrencyRows extends Table {
  TextColumn get householdId => text()();
  TextColumn get currency => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {householdId};
}

class ExpenseRows extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  RealColumn get principalAmount => real()();
  TextColumn get currency => text()();
  TextColumn get categoryCode => text()();
  BoolColumn get categoryCustom =>
      boolean().withDefault(const Constant(false))();
  TextColumn get recordedBy => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get petId => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExpenseShareRows extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId => text()();
  TextColumn get participantId => text()();
  RealColumn get amount => real()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ServiceContactRows extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get name => text()();
  TextColumn get role => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get bookingUrl => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ServiceAppointmentRows extends Table {
  TextColumn get id => text()();
  TextColumn get contactId => text()();
  TextColumn get householdId => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get recordedBy => text()();
  TextColumn get petId => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
