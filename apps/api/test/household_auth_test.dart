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

  test('reset request + complete [REQ-AUTH-003]', () async {
    await http.register(email: 'maria@muru.app', password: 'secret123');
    final asked = await http.requestReset(email: 'maria@muru.app');
    expect(asked.status, 200);
    final token = asked.body['token']! as String;
    expect(token, isNotEmpty);
    // Opaque: unknown email gets same-shaped token, not a distinguishable marker.
    final unknown = await http.requestReset(email: 'nobody@muru.app');
    expect(unknown.status, 200);
    expect((unknown.body['token'] as String).startsWith('prt-'), isFalse);

    final done = await http.resetComplete(token: token, newPassword: 'new-secret9');
    expect(done.status, 200);
    expect(
      (await http.login(email: 'maria@muru.app', password: 'new-secret9')).status,
      200,
    );
  });

  test('household token is not an admin-shaped credential [REQ-ADMIN-001]', () async {
    final reg = await http.register(email: 'maria@muru.app', password: 'secret123');
    final token = reg.body['token']! as String;
    expect(token.contains('admin'), isFalse);
  });

  test('handlers validate email via EmailAddress VO', () async {
    // Empty email rejected at boundary.
    final bad = await http.register(email: '', password: 'secret123');
    expect(bad.status, 400);
    expect(EmailAddress('maria@muru.app').value, 'maria@muru.app');
  });
}
