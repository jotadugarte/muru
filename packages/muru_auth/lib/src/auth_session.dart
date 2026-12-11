import 'package:muru_domain/muru_domain.dart';

class AuthSession {
  AuthSession({required this.userId, required this.email, required this.token});
  final UserId userId;
  final EmailAddress email;
  final String token;
}

/// REQ-AUTH-001
class AuthSessionService {
  AuthSession startSession(UserId userId, EmailAddress email) {
    assert(userId.value.isNotEmpty, 'pre: userId');
    final session = AuthSession(
      userId: userId,
      email: email,
      token: 'sess-${userId.value}',
    );
    assert(session.token.isNotEmpty, 'post: token');
    return session;
  }
}
