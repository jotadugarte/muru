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
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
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
          if (from < 3) {
            await m.addColumn(
              planCatalogCache,
              planCatalogCache.maxLocalDocumentBytes,
            );
          }
          if (from < 4) {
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
          if (from < 5) {
            await m.createTable(incidentRows);
          }
          if (from < 6) {
            await m.addColumn(planCatalogCache, planCatalogCache.maxPets);
            await m.addColumn(planCatalogCache, planCatalogCache.featuresJson);
          }
          if (from < 7) {
            await m.createTable(careTaskRows);
            await m.createTable(careTaskCompletionRows);
            await m.createTable(householdCurrencyRows);
            await m.createTable(expenseRows);
            await m.createTable(expenseShareRows);
            await m.createTable(serviceContactRows);
            await m.createTable(serviceAppointmentRows);
          }
          if (from < 8) {
            await m.addColumn(users, users.passwordHash);
            await m.createTable(passwordResetRows);
          }
          if (from < 9) {
            // Unique email for caregiver accounts (REQ-AUTH-002).
            await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS users_email_unique ON users (email)',
            );
          }
        },
      );
}
