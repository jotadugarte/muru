import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-PLAN-002 / REQ-DOC-007 / REQ-ADMIN-002
void main() {
  late SyncStore store;

  setUp(() async {
    store = await SyncStore.connect(
      endpoint: 'localhost',
      port: 5432,
      database: 'muru_test',
      username: 'muru',
      password: 'muru',
      sslMode: SslMode.disable,
    );
    await store.resetForTests();
  });

  tearDown(() async {
    await store.close();
  });

  test('[REQ-DOC-007] seeded tiers expose max file size and upload pace defaults', () async {
    final catalog = await store.catalog();
    for (final tier in catalog.tiers) {
      expect(tier.maxFileSizeBytes, 10 * 1024 * 1024);
      expect(tier.uploadPaceFiles, 20);
      expect(tier.uploadPaceWindowMinutes, 10);
    }
  });

  test('[REQ-DOC-007] admin can change one plan file cap without changing others', () async {
    await store.planCatalog.updateTier(
      id: 'free',
      maxSeats: 2,
      maxLocalDocumentBytes: 5 * 1024 * 1024,
      maxPets: 2,
      maxFileSizeBytes: 2 * 1024 * 1024,
      uploadPaceFiles: 5,
      uploadPaceWindowMinutes: 10,
      features: const {'ai': false, 'plusPermissions': false},
      updatedBy: 'adm',
    );
    final catalog = await store.catalog();
    final free = catalog.tiers.singleWhere((t) => t.id == 'free');
    final family = catalog.tiers.singleWhere((t) => t.id == 'family');
    expect(free.maxFileSizeBytes, 2 * 1024 * 1024);
    expect(free.uploadPaceFiles, 5);
    expect(family.maxFileSizeBytes, 10 * 1024 * 1024);
    expect(family.uploadPaceFiles, 20);
  });
}
