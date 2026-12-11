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
    );
  });

  tearDown(() async => db.close());

  test('issues magic link and calls email AND sms ports [REQ-INV-001]', () async {
    final issued = await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      actorRole: MemberRole.owner,
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+5068888',
      maxSeats: 4,
      currentMembers: 1,
    );
    expect(issued.code.value, isNotEmpty);
    expect(issued.magicLinkToken.value, isNotEmpty);
    expect(email.sent, isNotEmpty);
    expect(sms.sent, isNotEmpty);
  });

  test('member cannot invite [REQ-PAR-001]', () async {
    expect(
      () => invites.issue(
        householdId: HouseholdId('h1'),
        actor: UserId('member'),
        actorRole: MemberRole.member,
        inviteeContact: 'x@y.z',
        inviteePhone: '+1',
        maxSeats: 4,
        currentMembers: 1,
      ),
      throwsA(isA<ForbiddenException>()),
    );
  });

  test('accept invite creates member; reject second household [REQ-INV-001]', () async {
    final issued = await invites.issue(
      householdId: HouseholdId('h1'),
      actor: UserId('owner'),
      actorRole: MemberRole.owner,
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+506',
      maxSeats: 4,
      currentMembers: 1,
    );
    final session = auth.startSession(UserId('u2'), EmailAddress('friend@muru.app'));
    expect(session.userId.value, 'u2');

    await invites.accept(
      code: issued.code,
      userId: UserId('u2'),
      email: EmailAddress('friend@muru.app'),
      participantId: ParticipantId('p2'),
    );
    final household = await repo.getHousehold(HouseholdId('h1'));
    expect(household, isNotNull);

    // second household blocked via domain registry inside service
    await repo.createHouseholdWithOwner(
      userId: UserId('other-owner'),
      email: EmailAddress('o@muru.app'),
      householdId: HouseholdId('h2'),
      participantId: ParticipantId('p-o'),
    );
    final second = await invites.issue(
      householdId: HouseholdId('h2'),
      actor: UserId('other-owner'),
      actorRole: MemberRole.owner,
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+506',
      maxSeats: 4,
      currentMembers: 1,
    );
    expect(
      () => invites.accept(
        code: second.code,
        userId: UserId('u2'),
        email: EmailAddress('friend@muru.app'),
        participantId: ParticipantId('p3'),
      ),
      throwsA(isA<AlreadyInHouseholdException>()),
    );
  });
}
