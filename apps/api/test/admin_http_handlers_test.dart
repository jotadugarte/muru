import 'package:muru_api/src/admin_http.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-ADMIN-001 / REQ-PLAN-002 — HTTP handler auth gate
void main() {
  late SyncStore store;
  late AdminHttpHandlers handlers;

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
    handlers = AdminHttpHandlers(
      auth: store.adminAuth,
      catalog: store.planCatalog,
    );
  });

  tearDown(() async {
    await store.close();
  });

  test('updateTier rejects missing bearer [REQ-ADMIN-001]', () async {
    final result = await handlers.updateTier(
      bearerToken: null,
      tierId: 'free',
      body: {
        'maxSeats': 2,
        'maxLocalDocumentBytes': 1024,
        'maxPets': 1,
        'features': {'ai': false, 'plusPermissions': false},
      },
    );
    expect(result.status, 401);
  });

  test('[REQ-PLAN-002] updateTier rejects unknown tier and non-positive limits', () async {
    await store.adminAuth.createAdmin(
      id: AdminUserId('adm-http-2'),
      email: EmailAddress('http2@muru.test'),
      password: 'http-secret2',
    );
    final login = await handlers.login(
      email: 'http2@muru.test',
      password: 'http-secret2',
    );
    final token = login.body['token']! as String;
    final unknown = await handlers.updateTier(
      bearerToken: token,
      tierId: 'enterprise',
      body: {
        'maxSeats': 2,
        'maxLocalDocumentBytes': 1024,
        'maxPets': 1,
        'features': {'ai': false, 'plusPermissions': false},
      },
    );
    expect(unknown.status, 400);
    final badLimits = await handlers.updateTier(
      bearerToken: token,
      tierId: 'free',
      body: {
        'maxSeats': 0,
        'maxLocalDocumentBytes': 1024,
        'maxPets': 1,
        'features': {'ai': false, 'plusPermissions': false},
      },
    );
    expect(badLimits.status, 400);
  });

  test('login + updateTier succeeds [REQ-PLAN-002]', () async {
    await store.adminAuth.createAdmin(
      id: AdminUserId('adm-http'),
      email: EmailAddress('http@muru.test'),
      password: 'http-secret1',
    );
    final login = await handlers.login(
      email: 'http@muru.test',
      password: 'http-secret1',
    );
    expect(login.status, 200);
    final token = login.body['token']! as String;
    final updated = await handlers.updateTier(
      bearerToken: token,
      tierId: 'family',
      body: {
        'maxSeats': 5,
        'maxLocalDocumentBytes': 4096,
        'maxPets': 2,
        'features': {'ai': true, 'plusPermissions': true},
      },
    );
    expect(updated.status, 200);
    expect(updated.body['maxSeats'], 5);
    expect((updated.body['features']! as Map)['ai'], isTrue);
  });
}
