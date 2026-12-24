import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Users,
  PasswordResetRows,
  Households,
  Participantes,
  Pets,
  InviteRows,
  PlanCatalogCache,
  FeedingScheduleRows,
  FeedingLogRows,
  CalendarEventRows,
  Medications,
  Vaccines,
  LocalDocumentRows,
  DocumentMetaDeleteRows,
  WeightEntryRows,
  ClinicalNoteRows,
  LabResultRows,
  TreatmentPlanRows,
  IncidentRows,
  CareTaskRows,
  CareTaskCompletionRows,
  HouseholdCurrencyRows,
  ExpenseRows,
  ExpenseShareRows,
  ServiceContactRows,
  ServiceAppointmentRows,
])
class MuruDatabase extends _$MuruDatabase {
  MuruDatabase(super.e);

  /// Platform executor: Native SQLite in VM/mobile tests; WebDatabase on web.
  MuruDatabase.memory() : super(openConnection());

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: _onUpgrade,
      );

  Future<void> _onUpgrade(Migrator m, int from, int to) async {
    await _upgradeThrough(m, from, 2, 7);
    await _upgradeThrough(m, from, 8, 12);
  }

  Future<void> _upgradeThrough(
    Migrator m,
    int from,
    int start,
    int end,
  ) async {
    const maxVersion = 12;
    var version = start;
    var steps = 0;
    while (version <= end && steps < maxVersion) {
      steps++;
      if (from < version) await _runUpgrade(m, version);
      version++;
    }
  }

  Future<void> _runUpgrade(Migrator m, int version) async {
    if (version <= 7) return _runUpgradeEarly(m, version);
    return _runUpgradeLate(m, version);
  }

  Future<void> _runUpgradeEarly(Migrator m, int version) async {
    if (version == 2) return _upgradeToV2(m);
    if (version == 3) return _upgradeToV3(m);
    if (version == 4) return _upgradeToV4(m);
    if (version == 5) return _upgradeToV5(m);
    if (version == 6) return _upgradeToV6(m);
    if (version == 7) return _upgradeToV7(m);
  }

  Future<void> _runUpgradeLate(Migrator m, int version) async {
    if (version == 8) return _upgradeToV8(m);
    if (version == 9) return _upgradeToV9();
    if (version == 10) return _upgradeToV10(m);
    if (version == 11) return _upgradeToV11(m);
    if (version == 12) return _upgradeToV12(m);
  }

  Future<void> _upgradeToV2(Migrator m) async {
    await _addColumnIfMissing(m, pets, pets.physique);
    await _addColumnIfMissing(m, pets, pets.ageLabel);
    await _addColumnIfMissing(m, pets, pets.personality);
    await _addColumnIfMissing(m, pets, pets.likes);
    await _addColumnIfMissing(m, pets, pets.fears);
    await _addColumnIfMissing(m, pets, pets.treatsToysFood);
    await _addColumnIfMissing(m, pets, pets.careInstructions);
    await _addColumnIfMissing(m, pets, pets.medicalNotes);
    await _addColumnIfMissing(m, pets, pets.photoPath);
    await _addColumnIfMissing(m, pets, pets.archived);
    await _createTableIfMissing(m, feedingScheduleRows);
    await _createTableIfMissing(m, feedingLogRows);
    await _createTableIfMissing(m, calendarEventRows);
    await _createTableIfMissing(m, medications);
    await _createTableIfMissing(m, vaccines);
    await _createTableIfMissing(m, localDocumentRows);
  }

  Future<void> _upgradeToV3(Migrator m) async {
    await _addColumnIfMissing(
      m,
      planCatalogCache,
      planCatalogCache.maxLocalDocumentBytes,
    );
  }

  Future<void> _upgradeToV4(Migrator m) async {
    await _addColumnIfMissing(m, pets, pets.preferredWeightUnit);
    await _addColumnIfMissing(m, medications, medications.status);
    await _addColumnIfMissing(m, medications, medications.startedAt);
    await _addColumnIfMissing(m, medications, medications.endedAt);
    await _addColumnIfMissing(m, medications, medications.note);
    await _addColumnIfMissing(m, vaccines, vaccines.status);
    await _addColumnIfMissing(m, vaccines, vaccines.appliedAt);
    await _addColumnIfMissing(
      m,
      calendarEventRows,
      calendarEventRows.linkedTreatmentPlanId,
    );
    await _createTableIfMissing(m, weightEntryRows);
    await _createTableIfMissing(m, clinicalNoteRows);
    await _createTableIfMissing(m, labResultRows);
    await _createTableIfMissing(m, treatmentPlanRows);
  }

  Future<void> _upgradeToV5(Migrator m) async {
    await _createTableIfMissing(m, incidentRows);
  }

  Future<void> _upgradeToV6(Migrator m) async {
    await _addColumnIfMissing(m, planCatalogCache, planCatalogCache.maxPets);
    await _addColumnIfMissing(
      m,
      planCatalogCache,
      planCatalogCache.featuresJson,
    );
  }

  Future<void> _upgradeToV7(Migrator m) async {
    await _createTableIfMissing(m, careTaskRows);
    await _createTableIfMissing(m, careTaskCompletionRows);
    await _createTableIfMissing(m, householdCurrencyRows);
    await _createTableIfMissing(m, expenseRows);
    await _createTableIfMissing(m, expenseShareRows);
    await _createTableIfMissing(m, serviceContactRows);
    await _createTableIfMissing(m, serviceAppointmentRows);
  }

  Future<void> _upgradeToV8(Migrator m) async {
    await _addColumnIfMissing(m, users, users.passwordHash);
    await _createTableIfMissing(m, passwordResetRows);
  }

  Future<void> _upgradeToV9() async {
    // Unique email for caregiver accounts (REQ-AUTH-002).
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS users_email_unique ON users (email)',
    );
  }

  Future<void> _upgradeToV10(Migrator m) async {
    await _addColumnIfMissing(
      m,
      planCatalogCache,
      planCatalogCache.maxFileSizeBytes,
    );
    await _addColumnIfMissing(
      m,
      planCatalogCache,
      planCatalogCache.uploadPaceFiles,
    );
    await _addColumnIfMissing(
      m,
      planCatalogCache,
      planCatalogCache.uploadPaceWindowMinutes,
    );
  }

  Future<void> _upgradeToV11(Migrator m) async {
    // v4 createTable uses the current lab columns, including this one.
    await _addColumnIfMissing(m, labResultRows, labResultRows.attachmentMissing);
  }

  Future<void> _upgradeToV12(Migrator m) async {
    await _createTableIfMissing(m, documentMetaDeleteRows);
  }

  /// Historical upgrades may already have a column from a later createTable.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    assert(table.actualTableName.isNotEmpty, 'pre: table');
    assert(column.name.isNotEmpty, 'pre: column');
    if (await _columnExists(table.actualTableName, column.name)) return;
    await m.addColumn(table, column);
  }

  Future<void> _createTableIfMissing(Migrator m, TableInfo table) async {
    assert(table.actualTableName.isNotEmpty, 'pre: table');
    if (await _tableExists(table.actualTableName)) return;
    await m.createTable(table);
  }

  Future<bool> _columnExists(String table, String column) async {
    assert(table.isNotEmpty, 'pre: table');
    final rows = await customSelect('PRAGMA table_info($table)').get();
    const max = 256;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (row.read<String>('name') == column) return true;
    }
    return false;
  }

  Future<bool> _tableExists(String table) async {
    assert(table.isNotEmpty, 'pre: table');
    final rows = await customSelect(
      'SELECT name FROM sqlite_master WHERE type = ? AND name = ?',
      variables: [Variable<String>('table'), Variable<String>(table)],
    ).get();
    return rows.isNotEmpty;
  }
}
