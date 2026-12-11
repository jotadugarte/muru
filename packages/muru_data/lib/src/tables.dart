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
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {tier};
}
