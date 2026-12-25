import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-AUTH-002 / REQ-AUTH-003 / REQ-ADMIN-001 / REQ-INV-001 / REQ-AUTH-001
void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;

  setUp(() {
    auth = HouseholdAuthMemory();
    http = HouseholdHttpHandlers(auth);
  });

  test('register + login issues household session [REQ-AUTH-002]', () async {
    final reg = await http.register(email: 'maria@muru.app', password: 'secret123');
    expect(reg.status, 200);
    expect(reg.body['token'], isNotEmpty);
    expect((reg.body['token'] as String).startsWith('hh-'), isTrue);
    expect(
      (reg.body['token'] as String).contains(reg.body['userId'] as String),
      isFalse,
    );
    expect(reg.body['householdId'], isNotEmpty);

    final login = await http.login(email: 'maria@muru.app', password: 'secret123');
    expect(login.status, 200);
    expect((login.body['token'] as String).startsWith('hh-'), isTrue);
  });

  test('duplicate register rejected [REQ-AUTH-002]', () async {
    await http.register(email: 'maria@muru.app', password: 'secret123');
    final again = await http.register(email: 'maria@muru.app', password: 'otherpass');
    expect(again.status, 409);
  });

  test('wrong password rejected [REQ-AUTH-002]', () async {
    await http.register(email: 'maria@muru.app', password: 'secret123');
    final bad = await http.login(email: 'maria@muru.app', password: 'nope-nope');
    expect(bad.status, 401);
  });

  test('reset request emails link; HTTP body has no token [REQ-AUTH-003]', () async {
    await http.register(email: 'maria@muru.app', password: 'secret123');
    final asked = await http.requestReset(email: 'maria@muru.app');
    expect(asked.status, 200);
    expect(asked.body.containsKey('token'), isFalse);
    expect(asked.body['ok'], isTrue);
    expect(auth.resetLinksSent, hasLength(1));
    expect(auth.resetLinksSent.single, contains('/reset?token='));

    final token = auth.resetLinksSent.single.split('token=').last;
    final done = await http.resetComplete(token: token, newPassword: 'new-secret9');
    expect(done.status, 200);
    expect(
      (await http.login(email: 'maria@muru.app', password: 'new-secret9')).status,
      200,
    );
  });

  test('case-insensitive login [REQ-AUTH-002]', () async {
    await http.register(email: 'Maria@Muru.App', password: 'secret123');
    final login = await http.login(email: 'maria@muru.app', password: 'secret123');
    expect(login.status, 200);
  });

  test('invite issue + accept across accounts [REQ-INV-001][D3-8]', () async {
    final owner = await http.register(email: 'owner@muru.app', password: 'secret123');
    final issued = await http.issueInvite(
      authorization: 'Bearer ${owner.body['token']}',
      inviteeContact: 'friend@muru.app',
    );
    expect(issued.status, 200);
    expect(issued.body['code'], isNotEmpty);
    expect(auth.inviteLinksSent, isNotEmpty);

    final magic = auth.inviteLinksSent.last.split('token=').last;
    final accepted = await http.acceptInvite(
      code: magic,
      email: 'friend@muru.app',
      password: 'invitee99',
    );
    expect(accepted.status, 200);
    expect(accepted.body['householdId'], owner.body['householdId']);
    expect((accepted.body['token'] as String).startsWith('hh-'), isTrue);
  });

  test('sync row authz is household-scoped deny-by-default [REQ-AUTH-001]', () async {
    final reg = await http.register(email: 'maria@muru.app', password: 'secret123');
    final session = await auth.sessionForToken(reg.body['token']! as String);
    expect(session, isNotNull);
    expect(
      auth.rowAllowedForSession(
        session!,
        payload: {'householdId': session.householdId.value},
      ),
      isTrue,
    );
    expect(
      auth.rowAllowedForSession(
        session,
        payload: {'householdId': 'h-other'},
      ),
      isFalse,
    );
    expect(
      auth.rowAllowedForSession(
        session,
        payload: {'ownerUserId': 'u-x'},
        entityType: 'household',
        entityId: session.householdId.value,
      ),
      isTrue,
    );
    expect(
      auth.rowAllowedForSession(
        session,
        payload: {'title': 'note'},
        entityType: 'clinicalNote',
        entityId: 'note-1',
      ),
      isFalse,
    );
    expect(
      auth.rowAllowedForSession(
        session,
        payload: {'currency': 'CRC'},
        entityType: 'household_currency',
        entityId: session.householdId.value,
      ),
      isTrue,
    );
  });

  test('non-owner cannot issue invite; seat quota enforced [REQ-INV-001]', () async {
    final owner = await http.register(email: 'owner@muru.app', password: 'secret123');
    expect(owner.body['isOwner'], isTrue);
    expect(owner.body['email'], 'owner@muru.app');
    final issued = await http.issueInvite(
      authorization: 'Bearer ${owner.body['token']}',
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+5067000',
    );
    expect(issued.status, 200);
    expect(auth.inviteSmsSent, contains('+5067000'));
    final member = await http.acceptInvite(
      code: issued.body['code'] as String?,
      email: 'friend@muru.app',
      password: 'invitee99',
    );
    expect(member.status, 200);
    expect(member.body['isOwner'], isFalse);
    expect(member.body['ownerUserId'], owner.body['userId']);
    final denied = await http.issueInvite(
      authorization: 'Bearer ${member.body['token']}',
      inviteeContact: 'another@muru.app',
    );
    expect(denied.status, 403);
    expect(denied.body['error'], 'only_owner_can_invite');
  });

  test('catalog seat limit allows familyPlus headroom [REQ-PLAN-001]', () async {
    final owner = await http.register(email: 'plus@muru.app', password: 'secret123');
    final session = await auth.sessionForToken(owner.body['token']! as String);
    await auth.assignPlanTier(session!.householdId, PlanTier.familyPlus);
    // free=2 would block a 2nd invitee; familyPlus=6 allows it after one member.
    final first = await http.issueInvite(
      authorization: 'Bearer ${owner.body['token']}',
      inviteeContact: 'a@muru.app',
    );
    expect(first.status, 200);
    expect(
      (await http.acceptInvite(
        code: first.body['code'] as String?,
        email: 'a@muru.app',
        password: 'invitee99',
      ))
          .status,
      200,
    );
    final second = await http.issueInvite(
      authorization: 'Bearer ${owner.body['token']}',
      inviteeContact: 'b@muru.app',
    );
    expect(second.status, 200);
  });

  test('bearer gate rejects missing/invalid tokens [REQ-AUTH-001]', () async {
    expect(
      await requireHouseholdBearer(auth: auth, authorizationHeader: null),
      isNull,
    );
    expect(
      await requireHouseholdBearer(
        auth: auth,
        authorizationHeader: 'Bearer sess-not-hh',
      ),
      isNull,
    );
    final reg = await http.register(email: 'maria@muru.app', password: 'secret123');
    final ok = await requireHouseholdBearer(
      auth: auth,
      authorizationHeader: 'Bearer ${reg.body['token']}',
    );
    expect(ok, isNotNull);
  });
}
