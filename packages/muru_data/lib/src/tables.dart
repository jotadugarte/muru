import 'package:drift/drift.dart';

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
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
  DateTimeColumn get writtenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Vaccines extends Table {
  TextColumn get id => text()();
  TextColumn get petId => text()();
  TextColumn get name => text()();
  DateTimeColumn get dueAt => dateTime()();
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
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {tier};
}
