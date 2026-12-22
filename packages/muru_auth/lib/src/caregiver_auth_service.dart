import 'dart:convert';
import 'dart:math';

import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';

import 'auth_session.dart';
import 'caregiver_password.dart';
import 'delivery.dart';

/// Caregiver signup / login / reset. REQ-AUTH-002 / REQ-AUTH-003
class CaregiverAuthService {
  CaregiverAuthService({
    required this.repo,
    required this.email,
    CaregiverPasswordHasher? hasher,
    AuthSessionService? sessions,
    this.householdWebBaseUrl = 'https://household.muru.app',
  })  : hasher = hasher ?? CaregiverPasswordHasher(),
        sessions = sessions ?? AuthSessionService();

  final CimientosRepository repo;
  final EmailDelivery email;
  final CaregiverPasswordHasher hasher;
  final AuthSessionService sessions;
  final String householdWebBaseUrl;

  /// Sets password on an existing or new user row. REQ-AUTH-002
  Future<AuthSession> registerWithPassword({
    required UserId userId,
    required EmailAddress emailAddress,
    required String password,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    assert(
      password.length >= CaregiverPasswordHasher.minPasswordLength,
      'pre: password length',
    );
    if (password.length < CaregiverPasswordHasher.minPasswordLength) {
      throw ArgumentError(
        'password must be at least ${CaregiverPasswordHasher.minPasswordLength} characters',
      );
    }
    final hash = hasher.hash(password);
    await repo.setUserPassword(userId: userId, email: emailAddress, passwordHash: hash);
    final stored = await repo.getUser(userId);
    assert(stored?.passwordHash == hash, 'post: passwordHash stored');
    final session = sessions.startSession(userId, emailAddress);
    if (session.token.isEmpty || !session.token.startsWith('hh-')) {
      throw StateError('household session token required');
    }
    assert(session.token.startsWith('hh-'), 'post: hh session');
    return session;
  }

  Future<AuthSession?> login({
    required EmailAddress emailAddress,
    required String password,
  }) async {
    if (password.isEmpty) return null;
    final user = await repo.findUserByEmail(emailAddress);
    if (user == null || user.passwordHash == null) return null;
    if (!hasher.verify(password, user.passwordHash!)) return null;
    return sessions.startSession(user.id, user.email);
  }

  Future<PasswordResetToken> requestPasswordReset({
    required EmailAddress emailAddress,
  }) async {
    // Always mint an opaque token so responses do not leak account existence.
    final token = PasswordResetToken(_opaqueResetToken());
    final user = await repo.findUserByEmail(emailAddress);
    if (user != null) {
      final expires = DateTime.now().toUtc().add(const Duration(hours: 2));
      await repo.savePasswordResetToken(
        token: token,
        userId: user.id,
        expiresAt: expires,
      );
      final link = '$householdWebBaseUrl/reset?token=${token.value}';
      await email.sendMagicLink(to: emailAddress.value, token: link);
    }
    assert(token.value.isNotEmpty, 'post: token');
    return token;
  }

  String _opaqueResetToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  Future<AuthSession?> completePasswordReset({
    required PasswordResetToken token,
    required String newPassword,
  }) async {
    assert(token.value.isNotEmpty, 'pre: reset token');
    assert(
      newPassword.length >= CaregiverPasswordHasher.minPasswordLength,
      'pre: password length',
    );
    if (newPassword.length < CaregiverPasswordHasher.minPasswordLength) {
      throw ArgumentError(
        'password must be at least ${CaregiverPasswordHasher.minPasswordLength} characters',
      );
    }
    final row = await repo.consumePasswordResetToken(token);
    if (row == null) return null;
    final hash = hasher.hash(newPassword);
    await repo.updateUserPasswordHash(userId: row.userId, passwordHash: hash);
    final user = await repo.getUser(row.userId);
    if (user == null) return null;
    assert(user.passwordHash == hash, 'post: passwordHash updated');
    final session = sessions.startSession(user.id, user.email);
    assert(session.token.startsWith('hh-'), 'post: hh session');
    return session;
  }
}
