import 'dart:math';

import 'package:muru_domain/muru_domain.dart';

class AuthSession {
  AuthSession({required this.userId, required this.email, required this.token});
  final UserId userId;
  final EmailAddress email;
  final String token;
}

/// REQ-AUTH-001 — tokens match API household shape (`hh-…`), never admin.
class AuthSessionService {
  AuthSession startSession(UserId userId, EmailAddress email) {
    if (userId.value.isEmpty) {
      throw ArgumentError('userId required');
    }
    final token =
        'hh-${userId.value}-${Random.secure().nextInt(1 << 32)}';
    final session = AuthSession(
      userId: userId,
      email: email,
      token: token,
    );
    if (!session.token.startsWith('hh-')) {
      throw StateError('household session token must use hh- prefix');
    }
    return session;
  }
}
