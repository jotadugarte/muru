import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-AUTH-002 / REQ-AUTH-003 / REQ-ADMIN-001 separation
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

    final login = await http.login(email: 'maria@muru.app', password: 'secret123');
    expect(login.status, 200);
    expect((login.body['token'] as String).startsWith('hh-'), isTrue);
  });

  test('duplicate register rejected [REQ-AUTH-002]', () async {
    await http.register(email: 'maria@muru.app', password: 'secret123');
    final again = await http.register(email: 'maria@muru.app', password: 'otherpass');
    expect(again.status, 409);
    final login = await http.login(email: 'maria@muru.app', password: 'secret123');
    expect(login.status, 200);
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

  test('household token is not an admin-shaped credential [REQ-ADMIN-001]', () async {
    final reg = await http.register(email: 'maria@muru.app', password: 'secret123');
    final token = reg.body['token']! as String;
    expect(token.contains('admin'), isFalse);
  });
}
