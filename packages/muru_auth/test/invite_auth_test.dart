import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-INV-001, REQ-AUTH-001, REQ-PAR-001, C5=A+C
void main() {
  late MuruDatabase db;
  late CimientosRepository repo;
  late FakeEmailDelivery email;
  late FakeSmsDelivery sms;
  late InviteService invites;
  late AuthSessionService auth;

  setUp(() async {
    db = MuruDatabase.memory();
    repo = CimientosRepository(db);
    email = FakeEmailDelivery();
    sms = FakeSmsDelivery();
    invites = InviteService(repo: repo, email: email, sms: sms);
    auth = AuthSessionService();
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
  });

  tearDown(() async => db.close());

  test('issues magic link and calls email AND sms ports [REQ-INV-001]', () async {
    final issued = await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+5068888',
    );
    expect(issued.code.value, isNotEmpty);
    expect(issued.magicLinkToken.value, isNotEmpty);
    expect(email.sent, isNotEmpty);
    expect(sms.sent, isNotEmpty);
    expect(
      InviteService.codeFromLaunchToken(issued.magicLinkToken.value).value,
      issued.code.value,
    );
  });

  test('member cannot invite [REQ-PAR-001]', () async {
    await repo.addMember(
      participantId: ParticipantId('p-member'),
      householdId: HouseholdId('h1'),
      userId: UserId('member'),
      email: EmailAddress('member@muru.app'),
      role: MemberRole.member,
    );
    expect(
      () => invites.issue(
        householdId: HouseholdId('h1'),
        actor: UserId('member'),
        inviteeContact: 'x@y.z',
        inviteePhone: '+1',
      ),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('accept invite creates member; reject second household [REQ-INV-001]', () async {
    final issued = await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+506',
    );
    final session = auth.startSession(UserId('u2'), EmailAddress('friend@muru.app'));
    expect(session.userId.value, 'u2');

    await invites.accept(
      code: issued.code,
      userId: UserId('u2'),
      email: EmailAddress('friend@muru.app'),
      participantId: ParticipantId('p2'),
      password: 'friend-secret',
    );
    expect(await repo.findInviteByCode(issued.code), isNull);
    expect(await repo.householdForUser(UserId('u2')), isNotNull);

    await repo.createHouseholdWithOwner(
      userId: UserId('other-owner'),
      email: EmailAddress('o@muru.app'),
      householdId: HouseholdId('h2'),
      participantId: ParticipantId('p-o'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repo.cachePlanCatalog([
      CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ]);
    final second = await invites.issue(
      householdId: HouseholdId('h2'),
      actor: UserId('other-owner'),
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+506',
    );
    expect(
      () => invites.accept(
        code: second.code,
        userId: UserId('u2'),
        email: EmailAddress('friend@muru.app'),
        participantId: ParticipantId('p3'),
        password: 'friend-secret',
      ),
      throwsA(isA<AlreadyInHouseholdException>()),
    );
  });

  test('invite email copy points invitee to browser [REQ-INV-001][REQ-WEB-001]', () async {
    await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+5068888',
    );
    expect(email.sent.single, contains('Open in browser'));
    expect(email.sent.single, contains('household.muru.app'));
  });
}
