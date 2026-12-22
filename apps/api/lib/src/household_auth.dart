import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';

/// Caregiver password hashing for API (distinct from AdminPasswordHasher). REQ-AUTH-002
class HouseholdPasswordHasher {
  static const int _iterations = 12000;
  static const int _saltBytes = 16;

  String hash(String password, {String? salt}) {
    assert(password.length >= 8, 'pre: password length');
    final usedSalt = salt ?? _randomSalt();
    var digest = sha256.convert(utf8.encode('$usedSalt:$password'));
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    final encoded = '$usedSalt\$${digest.toString()}';
    assert(!encoded.contains(password), 'post: hash hides password');
    return encoded;
  }

  bool verify(String password, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 2) return false;
    return hash(password, salt: parts[0]) == stored;
  }

  String _randomSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }
}

class HouseholdSession {
  HouseholdSession({
    required this.token,
    required this.userId,
    required this.email,
  });
  final String token;
  final UserId userId;
  final EmailAddress email;
}

/// In-memory household auth for API unit tests / local. REQ-AUTH-002 / REQ-AUTH-003
class HouseholdAuthMemory {
  HouseholdAuthMemory({HouseholdPasswordHasher? hasher})
      : _hasher = hasher ?? HouseholdPasswordHasher();

  final HouseholdPasswordHasher _hasher;
  final Map<String, _UserRow> _byEmail = {};
  final Map<String, HouseholdSession> _sessions = {};
  final Map<String, _ResetRow> _resets = {};

  Future<HouseholdSession> register({
    required String email,
    required String password,
    String? userId,
  }) async {
    assert(password.length >= 8, 'pre: password');
    final id = UserId(userId ?? 'u-${_byEmail.length + 1}');
    final mail = EmailAddress(email);
    final hash = _hasher.hash(password);
    _byEmail[email.toLowerCase()] = _UserRow(id: id, email: mail, hash: hash);
    return _mintSession(id, mail);
  }

  Future<HouseholdSession?> login({
    required String email,
    required String password,
  }) async {
    final row = _byEmail[email.toLowerCase()];
    if (row == null) return null;
    if (!_hasher.verify(password, row.hash)) return null;
    // Household credentials must not look like admin tokens.
    final session = await _mintSession(row.id, row.email);
    assert(!session.token.startsWith('admin-'), 'post: not admin token');
    return session;
  }

  Future<String> requestReset({required String email}) async {
    final row = _byEmail[email.toLowerCase()];
    if (row == null) return 'prt-unknown';
    final token = 'prt-${row.id.value}-${DateTime.now().millisecondsSinceEpoch}';
    _resets[token] = _ResetRow(
      userId: row.id,
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 2)),
    );
    return token;
  }

  Future<HouseholdSession?> completeReset({
    required String token,
    required String newPassword,
  }) async {
    final reset = _resets.remove(token);
    if (reset == null) return null;
    if (reset.expiresAt.isBefore(DateTime.now().toUtc())) return null;
    MapEntry<String, _UserRow>? emailEntry;
    for (final e in _byEmail.entries) {
      if (e.value.id == reset.userId) {
        emailEntry = e;
        break;
      }
    }
    if (emailEntry == null) return null;
    final hash = _hasher.hash(newPassword);
    _byEmail[emailEntry.key] = _UserRow(
      id: emailEntry.value.id,
      email: emailEntry.value.email,
      hash: hash,
    );
    return _mintSession(emailEntry.value.id, emailEntry.value.email);
  }

  Future<HouseholdSession?> sessionForToken(String token) async {
    return _sessions[token];
  }

  Future<HouseholdSession> _mintSession(UserId id, EmailAddress email) async {
    final token = 'hh-${id.value}-${Random.secure().nextInt(1 << 32)}';
    final session = HouseholdSession(token: token, userId: id, email: email);
    _sessions[token] = session;
    return session;
  }
}

class _UserRow {
  _UserRow({required this.id, required this.email, required this.hash});
  final UserId id;
  final EmailAddress email;
  final String hash;
}

class _ResetRow {
  _ResetRow({required this.userId, required this.expiresAt});
  final UserId userId;
  final DateTime expiresAt;
}

class HouseholdHttpHandlers {
  HouseholdHttpHandlers(this.auth);
  final HouseholdAuthMemory auth;

  Future<({int status, Map<String, Object?> body})> register({
    required String? email,
    required String? password,
  }) async {
    if (email == null || email.isEmpty || password == null || password.length < 8) {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
    final session = await auth.register(email: email, password: password);
    return (
      status: 200,
      body: {'token': session.token, 'userId': session.userId.value},
    );
  }

  Future<({int status, Map<String, Object?> body})> login({
    required String? email,
    required String? password,
  }) async {
    if (email == null || password == null) {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
    final session = await auth.login(email: email, password: password);
    if (session == null) {
      return (status: 401, body: {'error': 'invalid_credentials'});
    }
    return (
      status: 200,
      body: {'token': session.token, 'userId': session.userId.value},
    );
  }

  Future<({int status, Map<String, Object?> body})> resetComplete({
    required String? token,
    required String? newPassword,
  }) async {
    if (token == null || newPassword == null || newPassword.length < 8) {
      return (status: 400, body: {'error': 'token_and_password_required'});
    }
    final session = await auth.completeReset(token: token, newPassword: newPassword);
    if (session == null) {
      return (status: 401, body: {'error': 'invalid_token'});
    }
    return (
      status: 200,
      body: {'token': session.token, 'userId': session.userId.value},
    );
  }
}
