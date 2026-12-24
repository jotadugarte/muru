import 'dart:convert';
import 'dart:math';

import 'package:muru_domain/muru_domain.dart';

class AuthSession {
  AuthSession({
    required this.userId,
    required this.email,
    required this.token,
    this.householdId,
    this.isOwner,
    this.ownerUserId,
    this.planTier,
  });
  final UserId userId;
  final EmailAddress email;
  final String token;
  final HouseholdId? householdId;
  final bool? isOwner;
  final UserId? ownerUserId;
  final PlanTier? planTier;
}

/// REQ-AUTH-001 — opaque `hh-…` tokens (24 secure bytes), never admin-shaped.
class AuthSessionService {
  AuthSession startSession(UserId userId, EmailAddress email) {
    assert(userId.value.isNotEmpty, 'pre: userId');
    if (userId.value.isEmpty) {
      throw ArgumentError('userId required');
    }
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    final token = 'hh-${base64UrlEncode(bytes)}';
    final session = AuthSession(
      userId: userId,
      email: email,
      token: token,
    );
    if (!session.token.startsWith('hh-') || session.token.contains(userId.value)) {
      throw StateError('household session token must be opaque hh- prefix');
    }
    assert(session.token.startsWith('hh-'), 'post: hh prefix');
    assert(!session.token.contains(userId.value), 'post: opaque');
    return session;
  }
}
