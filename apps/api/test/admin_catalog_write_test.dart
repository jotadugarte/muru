import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-PLAN-002 / REQ-ADMIN-001 — authenticated admin updates flags+limits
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

  test('admin updates flags and limits; GET reflects changes [REQ-PLAN-002]',
      () async {
    await store.adminAuth.createAdmin(
      id: AdminUserId('adm-write'),
      email: EmailAddress('writer@muru.test'),
      password: 'write-secret',
    );
    final session = await store.adminAuth.login(
      email: EmailAddress('writer@muru.test'),
      password: 'write-secret',
    );
    expect(session, isNotNull);

    final authed = await store.adminAuth.sessionForToken(session!.token);
    expect(authed, isNotNull);

    await store.planCatalog.updateTier(
      id: 'free',
      maxSeats: 3,
      maxLocalDocumentBytes: 2 * 1024 * 1024,
      maxPets: 1,
      features: const {'ai': true, 'plusPermissions': false, 'pets': true},
      updatedBy: authed!.adminUserId.value,
    );

    final catalog = await store.catalog();
    final free = catalog.tiers.singleWhere((t) => t.id == 'free');
    expect(free.maxSeats, 3);
    expect(free.maxLocalDocumentBytes, 2 * 1024 * 1024);
    expect(free.maxPets, 1);
    expect(free.features['ai'], isTrue);
    expect(free.features['plusPermissions'], isFalse);
    expect(free.features.containsKey('pets'), isFalse);
  });
}
