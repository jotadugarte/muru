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
    await m.addColumn(pets, pets.physique);
    await m.addColumn(pets, pets.ageLabel);
    await m.addColumn(pets, pets.personality);
    await m.addColumn(pets, pets.likes);
    await m.addColumn(pets, pets.fears);
    await m.addColumn(pets, pets.treatsToysFood);
    await m.addColumn(pets, pets.careInstructions);
    await m.addColumn(pets, pets.medicalNotes);
    await m.addColumn(pets, pets.photoPath);
    await m.addColumn(pets, pets.archived);
    await m.createTable(feedingScheduleRows);
    await m.createTable(feedingLogRows);
    await m.createTable(calendarEventRows);
    await m.createTable(medications);
    await m.createTable(vaccines);
    await m.createTable(localDocumentRows);
  }

  Future<void> _upgradeToV3(Migrator m) async {
    await m.addColumn(
      planCatalogCache,
      planCatalogCache.maxLocalDocumentBytes,
    );
  }

  Future<void> _upgradeToV4(Migrator m) async {
    await m.addColumn(pets, pets.preferredWeightUnit);
    await m.addColumn(medications, medications.status);
    await m.addColumn(medications, medications.startedAt);
    await m.addColumn(medications, medications.endedAt);
    await m.addColumn(medications, medications.note);
    await m.addColumn(vaccines, vaccines.status);
    await m.addColumn(vaccines, vaccines.appliedAt);
    await m.addColumn(
      calendarEventRows,
      calendarEventRows.linkedTreatmentPlanId,
    );
    await m.createTable(weightEntryRows);
    await m.createTable(clinicalNoteRows);
    await m.createTable(labResultRows);
    await m.createTable(treatmentPlanRows);
  }

  Future<void> _upgradeToV5(Migrator m) async {
    await m.createTable(incidentRows);
  }

  Future<void> _upgradeToV6(Migrator m) async {
    await m.addColumn(planCatalogCache, planCatalogCache.maxPets);
    await m.addColumn(planCatalogCache, planCatalogCache.featuresJson);
  }

  Future<void> _upgradeToV7(Migrator m) async {
    await m.createTable(careTaskRows);
    await m.createTable(careTaskCompletionRows);
    await m.createTable(householdCurrencyRows);
    await m.createTable(expenseRows);
    await m.createTable(expenseShareRows);
    await m.createTable(serviceContactRows);
    await m.createTable(serviceAppointmentRows);
  }

  Future<void> _upgradeToV8(Migrator m) async {
    await m.addColumn(users, users.passwordHash);
    await m.createTable(passwordResetRows);
  }

  Future<void> _upgradeToV9() async {
    // Unique email for caregiver accounts (REQ-AUTH-002).
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS users_email_unique ON users (email)',
    );
  }

  Future<void> _upgradeToV10(Migrator m) async {
    await m.addColumn(planCatalogCache, planCatalogCache.maxFileSizeBytes);
    await m.addColumn(planCatalogCache, planCatalogCache.uploadPaceFiles);
    await m.addColumn(
      planCatalogCache,
      planCatalogCache.uploadPaceWindowMinutes,
    );
  }

  Future<void> _upgradeToV11(Migrator m) async {
    await m.addColumn(labResultRows, labResultRows.attachmentMissing);
  }

  Future<void> _upgradeToV12(Migrator m) async {
    await m.createTable(documentMetaDeleteRows);
  }
}
