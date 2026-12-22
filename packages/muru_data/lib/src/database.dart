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
    if (from < 2) await _upgradeToV2(m);
    if (from < 3) await _upgradeToV3(m);
    if (from < 4) await _upgradeToV4(m);
    if (from < 5) await _upgradeToV5(m);
    if (from < 6) await _upgradeToV6(m);
    if (from < 7) await _upgradeToV7(m);
    if (from < 8) await _upgradeToV8(m);
    if (from < 9) await _upgradeToV9();
    if (from < 10) await _upgradeToV10(m);
    if (from < 11) await _upgradeToV11(m);
    if (from < 12) await _upgradeToV12(m);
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
