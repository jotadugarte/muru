import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';

/// Password hashing for AdminUser. REQ-ADMIN-001
class AdminPasswordHasher {
  static const int _iterations = 12000;
  static const int _saltBytes = 16;

  String hash(String password, {String? salt}) {
    assert(password.isNotEmpty, 'pre: password');
    final usedSalt = salt ?? _randomSalt();
    var digest = sha256.convert(utf8.encode('$usedSalt:$password'));
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    final encoded = '$usedSalt\$${digest.toString()}';
    assert(encoded.contains(r'$'), 'post: salted hash');
    return encoded;
  }

  bool verify(String password, String stored) {
    assert(stored.contains(r'$'), 'pre: stored hash format');
    final parts = stored.split(r'$');
    if (parts.length != 2) return false;
    final candidate = hash(password, salt: parts[0]);
    return candidate == stored;
  }

  String _randomSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }
}

class AdminUserRecord {
  AdminUserRecord({
    required this.id,
    required this.email,
    required this.passwordHash,
  });
  final AdminUserId id;
  final EmailAddress email;
  final String passwordHash;
}

class AdminSession {
  AdminSession({
    required this.token,
    required this.adminUserId,
    required this.email,
  });
  final String token;
  final AdminUserId adminUserId;
  final EmailAddress email;
}

/// AdminUser persistence + login. REQ-ADMIN-001
class AdminAuthStore {
  AdminAuthStore._(this._conn, this._hasher);
  final Connection _conn;
  final AdminPasswordHasher _hasher;

  static Future<AdminAuthStore> attach(Connection conn) async {
    final store = AdminAuthStore._(conn, AdminPasswordHasher());
    await store._ensureSchema();
    return store;
  }

  Future<void> _ensureSchema() async {
    await _conn.execute('SELECT pg_advisory_lock(88001)');
    try {
      await _conn.execute('''
CREATE TABLE IF NOT EXISTS admin_users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
)
''');
      await _conn.execute('''
CREATE TABLE IF NOT EXISTS admin_sessions (
  token TEXT PRIMARY KEY,
  admin_user_id TEXT NOT NULL REFERENCES admin_users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
)
''');
    } finally {
      await _conn.execute('SELECT pg_advisory_unlock(88001)');
    }
  }

  Future<void> resetForTests() async {
    await _conn.execute('TRUNCATE admin_sessions, admin_users CASCADE');
  }

  Future<AdminUserRecord> createAdmin({
    required AdminUserId id,
    required EmailAddress email,
    required String password,
  }) async {
    assert(password.length >= 8, 'pre: password length');
    final passwordHash = _hasher.hash(password);
    assert(!passwordHash.contains(password), 'post: hash hides password');
    await _conn.execute(
      Sql.named(
        'INSERT INTO admin_users (id, email, password_hash) '
        'VALUES (@id, @email, @hash)',
      ),
      parameters: {
        'id': id.value,
        'email': email.value,
        'hash': passwordHash,
      },
    );
    return AdminUserRecord(id: id, email: email, passwordHash: passwordHash);
  }

  /// Seed first admin from env when table empty. RISK-BOOTSTRAP
  Future<AdminUserRecord?> bootstrapFromEnv({
    required String? email,
    required String? password,
    String id = 'admin-bootstrap-1',
  }) async {
    final count = await _conn.execute('SELECT COUNT(*) FROM admin_users');
    final existing = count.first[0] as int;
    if (existing > 0) return null;
    if (email == null || email.isEmpty || password == null || password.isEmpty) {
      return null;
    }
    return createAdmin(
      id: AdminUserId(id),
      email: EmailAddress(email),
      password: password,
    );
  }

  Future<AdminSession?> login({
    required EmailAddress email,
    required String password,
  }) async {
    assert(email.value.isNotEmpty, 'pre: email');
    final result = await _conn.execute(
      Sql.named(
        'SELECT id, email, password_hash FROM admin_users WHERE email = @email',
      ),
      parameters: {'email': email.value},
    );
    if (result.isEmpty) return null;
    final row = result.first;
    final hash = row[2] as String;
    if (!_hasher.verify(password, hash)) return null;
    final token = _newToken();
    final adminId = AdminUserId(row[0] as String);
    await _conn.execute(
      Sql.named(
        'INSERT INTO admin_sessions (token, admin_user_id) '
        'VALUES (@token, @id)',
      ),
      parameters: {'token': token, 'id': adminId.value},
    );
    final session = AdminSession(
      token: token,
      adminUserId: adminId,
      email: EmailAddress(row[1] as String),
    );
    assert(session.token.isNotEmpty, 'post: session token');
    return session;
  }

  Future<AdminSession?> sessionForToken(String token) async {
    if (token.trim().isEmpty) return null;
    final result = await _conn.execute(
      Sql.named('''
SELECT s.token, u.id, u.email
FROM admin_sessions s
JOIN admin_users u ON u.id = s.admin_user_id
WHERE s.token = @token
'''),
      parameters: {'token': token},
    );
    if (result.isEmpty) return null;
    final row = result.first;
    return AdminSession(
      token: row[0] as String,
      adminUserId: AdminUserId(row[1] as String),
      email: EmailAddress(row[2] as String),
    );
  }

  /// Household User credentials never authorize admin routes.
  Future<bool> householdCredentialsAuthorizeAdmin({
    required String email,
    required String password,
  }) async {
    // Explicit policy: even matching emails on household users do not
    // create admin sessions unless an AdminUser row verifies.
    final session = await login(
      email: EmailAddress(email),
      password: password,
    );
    return session != null;
  }

  String _newToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return 'adm_${base64UrlEncode(bytes)}';
  }
}
