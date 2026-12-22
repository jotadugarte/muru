/// Docs acceptance for D3 caregiver auth / web REQs (start-task step 2).
import 'dart:io';

void main() {
  final root = Directory.current.path;
  final spec = File('$root/docs/core/SPEC.md').readAsStringSync();
  final adr = File('$root/docs/core/ADRs/0002-caregiver-password-auth.md')
      .readAsStringSync();
  final schema = File('$root/docs/core/SCHEMA_REFERENCE.md').readAsStringSync();
  final arch = File('$root/docs/core/SYSTEM_ARCHITECTURE.md').readAsStringSync();

  final missing = <String>[];
  for (final req in [
    'REQ-AUTH-002',
    'REQ-AUTH-003',
    'REQ-WEB-001',
  ]) {
    if (!spec.contains(req)) missing.add('SPEC missing $req');
  }
  if (!adr.contains('PasswordHash')) missing.add('ADR-0002 missing PasswordHash');
  if (!adr.contains('AdminUser')) missing.add('ADR-0002 missing AdminUser separation');
  if (!schema.contains('passwordHash') && !schema.contains('password_hash')) {
    missing.add('SCHEMA missing password hash column');
  }
  if (!arch.contains('household_web')) {
    missing.add('SYSTEM_ARCHITECTURE missing household_web');
  }
  if (missing.isNotEmpty) {
    stderr.writeln(missing.join('\n'));
    exit(1);
  }
  stdout.writeln('D3 SPEC/ADR/SCHEMA/ARCH stubs OK');
}
