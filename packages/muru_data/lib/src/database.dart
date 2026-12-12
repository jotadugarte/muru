import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Users,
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
])
class MuruDatabase extends _$MuruDatabase {
  MuruDatabase(super.e);

  MuruDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 3;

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
        },
      );
}
