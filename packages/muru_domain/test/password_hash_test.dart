import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-AUTH-002
void main() {
  test('PasswordHash rejects empty and unsalted wire [REQ-AUTH-002]', () {
    expect(() => PasswordHash(''), throwsA(isA<ArgumentError>()));
    expect(() => PasswordHash('nosalt'), throwsA(isA<ArgumentError>()));
    expect(PasswordHash('salt\$digest').value, 'salt\$digest');
  });

  test('PasswordResetToken rejects empty [REQ-AUTH-003]', () {
    expect(() => PasswordResetToken(''), throwsA(isA<ArgumentError>()));
    expect(PasswordResetToken('prt-1').value, 'prt-1');
  });
}
