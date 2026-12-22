import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';

/// Caregiver password hashing for API (distinct from AdminPasswordHasher). REQ-AUTH-002
class HouseholdPasswordHasher {
  static const int _iterations = 12000;
  static const int _saltBytes = 16;

  String hash(String password, {String? salt}) {
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final usedSalt = salt ?? _randomSalt();
    var digest = sha256.convert(utf8.encode('$usedSalt:$password'));
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    final encoded = '$usedSalt\$${digest.toString()}';
    if (encoded.contains(password)) {
      throw StateError('hash must hide the password');
    }
    return encoded;
  }

  bool verify(String password, String stored) {
    if (password.length < 8) return false;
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

/// Shared in-memory household auth for API (middleware-scoped). REQ-AUTH-002 / REQ-AUTH-003
class HouseholdAuthMemory {
  HouseholdAuthMemory({
    HouseholdPasswordHasher? hasher,
    this.householdWebBaseUrl = 'https://household.muru.app',
    this.onSendResetEmail,
  }) : _hasher = hasher ?? HouseholdPasswordHasher();

  final HouseholdPasswordHasher _hasher;
  final String householdWebBaseUrl;

  /// Optional email port for reset links (REQ-AUTH-003).
  final Future<void> Function(String to, String resetLink)? onSendResetEmail;

  /// Links that would have been emailed (tests / local ops).
  final List<String> resetLinksSent = [];

  final Map<String, _UserRow> _byEmail = {};
  final Map<String, HouseholdSession> _sessions = {};
  final Map<String, _ResetRow> _resets = {};

  Future<HouseholdSession?> register({
    required EmailAddress email,
    required String password,
    String? userId,
  }) async {
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final key = email.normalized;
    if (_byEmail.containsKey(key)) {
      return null; // duplicate — caller maps to 409
    }
    final id = UserId(userId ?? 'u-${_byEmail.length + 1}');
    final hash = _hasher.hash(password);
    _byEmail[key] = _UserRow(id: id, email: email, hash: hash);
    return _mintSession(id, email);
  }

  Future<HouseholdSession?> login({
    required EmailAddress email,
    required String password,
  }) async {
    final row = _byEmail[email.normalized];
    if (row == null) return null;
    if (!_hasher.verify(password, row.hash)) return null;
    final session = await _mintSession(row.id, row.email);
    if (session.token.startsWith('admin-')) {
      throw StateError('household session must not look like admin');
    }
    return session;
  }

  /// Always returns an opaque token; persists + emails only when the account exists.
  Future<String> requestReset({required EmailAddress email}) async {
    final token = _opaqueToken();
    final row = _byEmail[email.normalized];
    if (row != null) {
      _resets[token] = _ResetRow(
        userId: row.id,
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 2)),
      );
      final link = '$householdWebBaseUrl/reset?token=$token';
      resetLinksSent.add(link);
      final send = onSendResetEmail;
      if (send != null) {
        await send(row.email.value, link);
      }
    }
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

  String _opaqueToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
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
    final parsed = _parseEmailPassword(email, password);
    if (parsed == null) {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
    try {
      final session = await auth.register(
        email: parsed.email,
        password: parsed.password,
      );
      if (session == null) {
        return (status: 409, body: {'error': 'email_already_registered'});
      }
      return (
        status: 200,
        body: {'token': session.token, 'userId': session.userId.value},
      );
    } on ArgumentError {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
  }

  Future<({int status, Map<String, Object?> body})> login({
    required String? email,
    required String? password,
  }) async {
    final parsed = _parseEmailPassword(email, password, requireLen: false);
    if (parsed == null) {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
    final session = await auth.login(
      email: parsed.email,
      password: parsed.password,
    );
    if (session == null) {
      return (status: 401, body: {'error': 'invalid_credentials'});
    }
    return (
      status: 200,
      body: {'token': session.token, 'userId': session.userId.value},
    );
  }

  Future<({int status, Map<String, Object?> body})> requestReset({
    required String? email,
  }) async {
    if (email == null || email.isEmpty) {
      return (status: 400, body: {'error': 'email_required'});
    }
    try {
      final mail = EmailAddress(email);
      // Mint/store server-side; never return the live token in the HTTP body.
      await auth.requestReset(email: mail);
      return (status: 200, body: {'ok': true});
    } on ArgumentError {
      return (status: 400, body: {'error': 'invalid_email'});
    }
  }

  Future<({int status, Map<String, Object?> body})> resetComplete({
    required String? token,
    required String? newPassword,
  }) async {
    if (token == null || newPassword == null || newPassword.length < 8) {
      return (status: 400, body: {'error': 'token_and_password_required'});
    }
    final session = await auth.completeReset(
      token: token,
      newPassword: newPassword,
    );
    if (session == null) {
      return (status: 401, body: {'error': 'invalid_token'});
    }
    return (
      status: 200,
      body: {'token': session.token, 'userId': session.userId.value},
    );
  }

  ({EmailAddress email, String password})? _parseEmailPassword(
    String? email,
    String? password, {
    bool requireLen = true,
  }) {
    if (email == null || email.isEmpty || password == null) return null;
    if (requireLen && password.length < 8) return null;
    try {
      return (email: EmailAddress(email), password: password);
    } on ArgumentError {
      return null;
    }
  }
}
