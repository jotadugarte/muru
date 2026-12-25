import 'package:muru_api/src/admin_http.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// Pass-5: omitted file-cap fields keep the stored tier values.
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

  test('[REQ-DOC-007] updateTier keeps omitted maxFileSizeBytes and pace fields', () async {
    await store.adminAuth.createAdmin(
      id: AdminUserId('adm-pass5'),
      email: EmailAddress('pass5@muru.test'),
      password: 'http-secret5',
    );
    await store.planCatalog.updateTier(
      id: 'family',
      maxSeats: 5,
      maxLocalDocumentBytes: 4096,
      maxPets: 2,
      maxFileSizeBytes: 2 * 1024 * 1024,
      uploadPaceFiles: 5,
      uploadPaceWindowMinutes: 15,
      features: const {'ai': true, 'plusPermissions': true},
      updatedBy: 'adm-pass5',
    );
    final login = await handlers.login(
      email: 'pass5@muru.test',
      password: 'http-secret5',
    );
    final token = login.body['token']! as String;
    final updated = await handlers.updateTier(
      bearerToken: token,
      tierId: 'family',
      body: {
        'maxSeats': 6,
        'maxLocalDocumentBytes': 8192,
        'maxPets': 3,
        'features': {'ai': true, 'plusPermissions': true},
      },
    );
    expect(updated.status, 200);
    expect(updated.body['maxSeats'], 6);
    expect(updated.body['maxFileSizeBytes'], 2 * 1024 * 1024);
    expect(updated.body['uploadPaceFiles'], 5);
    expect(updated.body['uploadPaceWindowMinutes'], 15);
  });
}
