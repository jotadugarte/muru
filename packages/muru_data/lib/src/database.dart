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
])
class MuruDatabase extends _$MuruDatabase {
  MuruDatabase(super.e);

  MuruDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;
}
