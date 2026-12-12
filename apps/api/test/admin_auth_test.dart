import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

/// REQ-ADMIN-001 — AdminUser email+password + bootstrap seed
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

  test('stores hashed password and verifies login [REQ-ADMIN-001]', () async {
    final created = await store.adminAuth.createAdmin(
      id: AdminUserId('adm-1'),
      email: EmailAddress('ops@muru.test'),
      password: 'correct-horse',
    );
    expect(created.passwordHash.contains('correct-horse'), isFalse);
    expect(created.passwordHash.contains(r'$'), isTrue);

    final ok = await store.adminAuth.login(
      email: EmailAddress('ops@muru.test'),
      password: 'correct-horse',
    );
    expect(ok, isNotNull);
    expect(ok!.token, startsWith('adm_'));

    final bad = await store.adminAuth.login(
      email: EmailAddress('ops@muru.test'),
      password: 'wrong-password',
    );
    expect(bad, isNull);
  });

  test('rejects household-only credentials for admin [REQ-ADMIN-001]', () async {
    // No AdminUser row exists for this household email.
    final authorized = await store.adminAuth.householdCredentialsAuthorizeAdmin(
      email: 'owner@hogar.test',
      password: 'hogar-secret',
    );
    expect(authorized, isFalse);

    final session = await store.adminAuth.login(
      email: EmailAddress('owner@hogar.test'),
      password: 'hogar-secret',
    );
    expect(session, isNull);
  });

  test('bootstrap seeds first admin from env when empty [REQ-ADMIN-001]', () async {
    final seeded = await store.adminAuth.bootstrapFromEnv(
      email: 'bootstrap@muru.test',
      password: 'bootstrap-pass',
    );
    expect(seeded, isNotNull);
    expect(seeded!.email.value, 'bootstrap@muru.test');

    final second = await store.adminAuth.bootstrapFromEnv(
      email: 'other@muru.test',
      password: 'other-pass',
    );
    expect(second, isNull);

    final login = await store.adminAuth.login(
      email: EmailAddress('bootstrap@muru.test'),
      password: 'bootstrap-pass',
    );
    expect(login, isNotNull);
  });
}
