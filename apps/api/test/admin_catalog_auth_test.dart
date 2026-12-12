import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-ADMIN-001 — admin catalog write rejected without auth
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

  test('missing admin session cannot authorize write [REQ-ADMIN-001]', () async {
    final session = await store.adminAuth.sessionForToken('');
    expect(session, isNull);
    final bogus = await store.adminAuth.sessionForToken('not-a-real-token');
    expect(bogus, isNull);
  });

  test('hogar owner login does not yield admin session [REQ-ADMIN-001]', () async {
    final session = await store.adminAuth.login(
      email: EmailAddress('dueno@hogar.test'),
      password: 'owner-pass',
    );
    expect(session, isNull);
  });
}
