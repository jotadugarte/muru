import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-AUTH-002 / REQ-AUTH-003 / ADR-0002
void main() {
  late MuruDatabase db;
  late CimientosRepository repo;
  late FakeEmailDelivery email;
  late CaregiverAuthService auth;

  setUp(() {
    db = MuruDatabase.memory();
    repo = CimientosRepository(db);
    email = FakeEmailDelivery();
    auth = CaregiverAuthService(repo: repo, email: email);
  });

  tearDown(() async => db.close());

  test('hashes password without storing raw [REQ-AUTH-002]', () {
    final hasher = CaregiverPasswordHasher();
    final hash = hasher.hash('correct-horse');
    expect(hash.value.contains('correct-horse'), isFalse);
    expect(hasher.verify('correct-horse', hash), isTrue);
    expect(hasher.verify('wrong-password', hash), isFalse);
    expect(() => hasher.hash('short'), throwsArgumentError);
  });

  test('session tokens use opaque hh- prefix [REQ-AUTH-001]', () async {
    final session = await auth.registerWithPassword(
      userId: UserId('u1'),
      emailAddress: EmailAddress('maria@muru.app'),
      password: 'secret123',
    );
    expect(session.token.startsWith('hh-'), isTrue);
    expect(session.token.contains('u1'), isFalse);
  });

  test('register and login with password [REQ-AUTH-002]', () async {
    final session = await auth.registerWithPassword(
      userId: UserId('u1'),
      emailAddress: EmailAddress('maria@muru.app'),
      password: 'secret123',
    );
    expect(session.token, isNotEmpty);

    final ok = await auth.login(
      emailAddress: EmailAddress('maria@muru.app'),
      password: 'secret123',
    );
    expect(ok?.userId.value, 'u1');

    final bad = await auth.login(
      emailAddress: EmailAddress('maria@muru.app'),
      password: 'nope-nope',
    );
    expect(bad, isNull);
  });

  test('password reset via emailed web link [REQ-AUTH-003]', () async {
    await auth.registerWithPassword(
      userId: UserId('u1'),
      emailAddress: EmailAddress('maria@muru.app'),
      password: 'secret123',
    );
    final token = await auth.requestPasswordReset(
      emailAddress: EmailAddress('maria@muru.app'),
    );
    expect(email.sent.single, contains('household.muru.app/reset'));
    expect(email.sent.single, contains(token.value));
    expect(token.value.startsWith('prt-'), isFalse);

    final session = await auth.completePasswordReset(
      token: token,
      newPassword: 'new-secret9',
    );
    expect(session?.userId.value, 'u1');

    expect(
      await auth.login(
        emailAddress: EmailAddress('maria@muru.app'),
        password: 'new-secret9',
      ),
      isNotNull,
    );
    expect(
      await auth.login(
        emailAddress: EmailAddress('maria@muru.app'),
        password: 'secret123',
      ),
      isNull,
    );
  });

  test('unknown email reset does not leak account existence [REQ-AUTH-003]', () async {
    final token = await auth.requestPasswordReset(
      emailAddress: EmailAddress('ghost@muru.app'),
    );
    expect(token.value, isNotEmpty);
    expect(token.value, isNot(equals('prt-unknown')));
    expect(email.sent, isEmpty);
  });

  test('accept invite requires password and stores hash [REQ-AUTH-002][REQ-INV-001]',
      () async {
    await repo.createHouseholdWithOwner(
      userId: UserId('owner'),
      email: EmailAddress('owner@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p-owner'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repo.cachePlanCatalog([
      CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ]);
    final invites = InviteService(repo: repo, email: email, sms: FakeSmsDelivery());
    final issued = await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+506',
    );
    await invites.accept(
      code: issued.code,
      userId: UserId('u2'),
      email: EmailAddress('friend@muru.app'),
      participantId: ParticipantId('p2'),
      password: 'invitee99',
    );
    final login = await auth.login(
      emailAddress: EmailAddress('friend@muru.app'),
      password: 'invitee99',
    );
    expect(login?.userId.value, 'u2');
  });
}
