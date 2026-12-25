import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-007 / REQ-PLAN-002
void main() {
  test('[REQ-DOC-007] persists max file size and upload pace in plan_catalog_cache', () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxFileSizeBytes: 2 * 1024 * 1024,
        uploadPaceFiles: 5,
        uploadPaceWindowMinutes: 10,
      ),
    ]);
    final cached = await repo.cachedPlanCatalog();
    expect(cached, hasLength(1));
    expect(cached.first.maxFileSizeBytes, 2 * 1024 * 1024);
    expect(cached.first.uploadPaceFiles, 5);
    expect(cached.first.uploadPaceWindowMinutes, 10);
    expect(await repo.localDocumentByteLimit(), 2 * 1024 * 1024);
    await db.close();
  });
}
