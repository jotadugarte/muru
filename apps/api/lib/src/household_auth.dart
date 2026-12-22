import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';

import 'package:muru_api/src/plan_catalog.dart';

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
    required this.householdId,
    required this.isOwner,
  });
  final String token;
  final UserId userId;
  final EmailAddress email;
  final HouseholdId householdId;
  final bool isOwner;
}

/// Durable-capable household auth for API. REQ-AUTH-002 / REQ-AUTH-003 / REQ-INV-001
class HouseholdAuthMemory {
  HouseholdAuthMemory({
    HouseholdPasswordHasher? hasher,
    this.householdWebBaseUrl = 'https://household.muru.app',
    this.onSendResetEmail,
    this.onSendInviteSms,
    this.persistPath,
    PlanCatalog Function()? catalogProvider,
  })  : _hasher = hasher ?? HouseholdPasswordHasher(),
        _catalogProvider = catalogProvider ?? PlanCatalogService.defaultCatalog;

  final HouseholdPasswordHasher _hasher;
  final String householdWebBaseUrl;
  final Future<void> Function(String to, String resetLink)? onSendResetEmail;
  final Future<void> Function(String to, String inviteLink)? onSendInviteSms;
  final String? persistPath;
  final PlanCatalog Function() _catalogProvider;
  final Map<String, String> _householdPlanTiers = {};

  final List<String> resetLinksSent = [];
  final List<String> inviteLinksSent = [];
  final List<String> inviteSmsSent = [];

  final Map<String, _UserRow> _byEmail = {};
  final Map<String, HouseholdSession> _sessions = {};
  final Map<String, _ResetRow> _resets = {};
  final Map<String, _InviteRow> _invites = {};

  /// Load users/invites/resets from JSON file when [persistPath] is set.
  Future<void> loadPersisted() async {
    final path = persistPath;
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (!await file.exists()) return;
    final raw = jsonDecode(await file.readAsString());
    if (raw is! Map) return;
    final users = raw['users'];
    if (users is List) {
      for (final u in users) {
        final map = Map<String, Object?>.from(u as Map);
        final email = EmailAddress(map['email']! as String);
        _byEmail[email.normalized] = _UserRow(
          id: UserId(map['id']! as String),
          email: email,
          hash: map['hash']! as String,
          householdId: HouseholdId(map['householdId']! as String),
          isOwner: map['isOwner'] == true,
        );
      }
    }
    final invites = raw['invites'];
    if (invites is List) {
      for (final i in invites) {
        final map = Map<String, Object?>.from(i as Map);
        _invites[map['code']! as String] = _InviteRow(
          code: map['code']! as String,
          householdId: HouseholdId(map['householdId']! as String),
        );
      }
    }
    final resets = raw['resets'];
    if (resets is List) {
      for (final r in resets) {
        final map = Map<String, Object?>.from(r as Map);
        _resets[map['token']! as String] = _ResetRow(
          userId: UserId(map['userId']! as String),
          expiresAt: DateTime.parse(map['expiresAt']! as String).toUtc(),
        );
      }
    }
  }

  Future<void> _persist() async {
    final path = persistPath;
    if (path == null || path.isEmpty) return;
    final payload = {
      'users': [
        for (final u in _byEmail.values)
          {
            'id': u.id.value,
            'email': u.email.value,
            'hash': u.hash,
            'householdId': u.householdId.value,
            'isOwner': u.isOwner,
          },
      ],
      'invites': [
        for (final i in _invites.values)
          {'code': i.code, 'householdId': i.householdId.value},
      ],
      'resets': [
        for (final e in _resets.entries)
          {
            'token': e.key,
            'userId': e.value.userId.value,
            'expiresAt': e.value.expiresAt.toIso8601String(),
          },
      ],
    };
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(payload));
  }

  Future<HouseholdSession?> register({
    required EmailAddress email,
    required String password,
    String? userId,
    String? householdId,
  }) async {
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final key = email.normalized;
    if (_byEmail.containsKey(key)) {
      return null;
    }
    final id = UserId(userId ?? 'u-${_opaqueId()}');
    final hid = HouseholdId(householdId ?? 'h-${id.value}');
    final hash = _hasher.hash(password);
    _byEmail[key] = _UserRow(
      id: id,
      email: email,
      hash: hash,
      householdId: hid,
      isOwner: true,
    );
    _householdPlanTiers[hid.value] = 'free';
    await _persist();
    return _mintSession(id, email, hid);
  }

  Future<HouseholdSession?> login({
    required EmailAddress email,
    required String password,
  }) async {
    final row = _byEmail[email.normalized];
    if (row == null) return null;
    if (!_hasher.verify(password, row.hash)) return null;
    return _mintSession(row.id, row.email, row.householdId);
  }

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
      await _persist();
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
    final updated = _UserRow(
      id: emailEntry.value.id,
      email: emailEntry.value.email,
      hash: hash,
      householdId: emailEntry.value.householdId,
      isOwner: emailEntry.value.isOwner,
    );
    _byEmail[emailEntry.key] = updated;
    await _persist();
    return _mintSession(updated.id, updated.email, updated.householdId);
  }

  /// Assign plan tier for seat limits (catalog-backed). REQ-PLAN-001
  void assignPlanTier(HouseholdId householdId, String tierId) {
    _householdPlanTiers[householdId.value] = tierId;
  }

  int maxSeatsFor(HouseholdId householdId) {
    final tierId = _householdPlanTiers[householdId.value] ?? 'free';
    final tiers = _catalogProvider().tiers;
    for (final t in tiers) {
      if (t.id == tierId) return t.maxSeats;
    }
    return tiers.isEmpty ? 2 : tiers.first.maxSeats;
  }

  UserId? ownerUserIdFor(HouseholdId householdId) {
    for (final u in _byEmail.values) {
      if (u.householdId == householdId && u.isOwner) return u.id;
    }
    return null;
  }

  Future<({String code, String magicToken, String webLink})?> issueInvite({
    required HouseholdSession actor,
    required String inviteeContact,
    String? inviteePhone,
    int? maxSeats,
  }) async {
    final actorRow = _byEmail[actor.email.normalized];
    if (actorRow == null ||
        !actorRow.isOwner ||
        actorRow.householdId != actor.householdId) {
      throw StateError('only household owner can invite');
    }
    final seats = maxSeats ?? maxSeatsFor(actor.householdId);
    final members = _byEmail.values
        .where((u) => u.householdId == actor.householdId)
        .length;
    if (members >= seats) {
      throw StateError('seat quota exceeded');
    }
    final code = _inviteCode();
    _invites[code] = _InviteRow(code: code, householdId: actor.householdId);
    final magic = 'ml-$code';
    final webLink = '$householdWebBaseUrl/invite?token=$magic';
    inviteLinksSent.add(webLink);
    final message = 'Open in browser: $webLink';
    final sendEmail = onSendResetEmail;
    if (sendEmail != null && inviteeContact.contains('@')) {
      await sendEmail(inviteeContact, message);
    }
    final phone = inviteePhone ??
        (!inviteeContact.contains('@') ? inviteeContact : null);
    if (phone != null && phone.isNotEmpty) {
      inviteSmsSent.add(phone);
      final sendSms = onSendInviteSms;
      if (sendSms != null) {
        await sendSms(phone, message);
      }
    }
    await _persist();
    return (code: code, magicToken: magic, webLink: webLink);
  }

  Future<HouseholdSession?> acceptInvite({
    required String codeOrMagic,
    required EmailAddress email,
    required String password,
  }) async {
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final code = codeOrMagic.startsWith('ml-')
        ? codeOrMagic.substring(3)
        : codeOrMagic;
    final invite = _invites[code];
    if (invite == null) return null;
    final key = email.normalized;
    if (_byEmail.containsKey(key)) {
      return null; // email taken — keep invite for another attempt
    }
    final members = _byEmail.values
        .where((u) => u.householdId == invite.householdId)
        .length;
    if (members >= maxSeatsFor(invite.householdId)) {
      throw StateError('seat quota exceeded');
    }
    _invites.remove(code);
    final id = UserId('u-${_opaqueId()}');
    final hash = _hasher.hash(password);
    _byEmail[key] = _UserRow(
      id: id,
      email: email,
      hash: hash,
      householdId: invite.householdId,
      isOwner: false,
    );
    await _persist();
    return _mintSession(id, email, invite.householdId);
  }

  Future<HouseholdSession?> sessionForToken(String token) async {
    return _sessions[token];
  }

  /// Deny-by-default household scope. REQ-AUTH-001
  bool rowAllowedForSession(
    HouseholdSession session, {
    required Map<String, Object?> payload,
    String? entityType,
    String? entityId,
  }) {
    final hid = payload['householdId'];
    if (hid != null) {
      return hid == session.householdId.value;
    }
    // Household / currency entity id *is* the household id.
    if ((entityType == 'household' || entityType == 'household_currency') &&
        entityId != null) {
      return entityId == session.householdId.value;
    }
    return false;
  }

  Future<HouseholdSession> _mintSession(
    UserId id,
    EmailAddress email,
    HouseholdId householdId,
  ) async {
    final row = _byEmail[email.normalized];
    final token = 'hh-${_opaqueToken()}';
    final session = HouseholdSession(
      token: token,
      userId: id,
      email: email,
      householdId: householdId,
      isOwner: row?.isOwner ?? false,
    );
    _sessions[token] = session;
    return session;
  }

  String _opaqueToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _opaqueId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  String _inviteCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    final buf = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buf.write(alphabet[rand.nextInt(alphabet.length)]);
    }
    return buf.toString();
  }
}

class _UserRow {
  _UserRow({
    required this.id,
    required this.email,
    required this.hash,
    required this.householdId,
    required this.isOwner,
  });
  final UserId id;
  final EmailAddress email;
  final String hash;
  final HouseholdId householdId;
  final bool isOwner;
}

class _ResetRow {
  _ResetRow({required this.userId, required this.expiresAt});
  final UserId userId;
  final DateTime expiresAt;
}

class _InviteRow {
  _InviteRow({required this.code, required this.householdId});
  final String code;
  final HouseholdId householdId;
}

class HouseholdHttpHandlers {
  HouseholdHttpHandlers(this.auth);
  final HouseholdAuthMemory auth;

  Map<String, Object?> _sessionBody(HouseholdSession session) {
    final ownerId = auth.ownerUserIdFor(session.householdId);
    return {
      'token': session.token,
      'userId': session.userId.value,
      'householdId': session.householdId.value,
      'email': session.email.value,
      'isOwner': session.isOwner,
      if (ownerId != null) 'ownerUserId': ownerId.value,
    };
  }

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
      return (status: 200, body: _sessionBody(session));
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
    return (status: 200, body: _sessionBody(session));
  }

  Future<({int status, Map<String, Object?> body})> requestReset({
    required String? email,
  }) async {
    if (email == null || email.isEmpty) {
      return (status: 400, body: {'error': 'email_required'});
    }
    try {
      final mail = EmailAddress(email);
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
    return (status: 200, body: _sessionBody(session));
  }

  Future<({int status, Map<String, Object?> body})> issueInvite({
    required String? authorization,
    required String? inviteeContact,
    String? inviteePhone,
  }) async {
    if (inviteeContact == null || inviteeContact.isEmpty) {
      return (status: 400, body: {'error': 'invitee_required'});
    }
    final session = await _sessionFromAuth(authorization);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    try {
      final issued = await auth.issueInvite(
        actor: session,
        inviteeContact: inviteeContact,
        inviteePhone: inviteePhone,
      );
      if (issued == null) {
        return (status: 500, body: {'error': 'invite_failed'});
      }
      return (
        status: 200,
        body: {
          'code': issued.code,
          'magicToken': issued.magicToken,
          'webLink': issued.webLink,
        },
      );
    } on StateError catch (e) {
      final msg = e.message;
      if (msg.contains('owner')) {
        return (status: 403, body: {'error': 'only_owner_can_invite'});
      }
      if (msg.contains('seat')) {
        return (status: 403, body: {'error': 'seat_quota_exceeded'});
      }
      return (status: 403, body: {'error': msg});
    }
  }

  Future<({int status, Map<String, Object?> body})> acceptInvite({
    required String? code,
    required String? email,
    required String? password,
  }) async {
    final parsed = _parseEmailPassword(email, password);
    if (parsed == null || code == null || code.isEmpty) {
      return (status: 400, body: {'error': 'code_email_password_required'});
    }
    try {
      final session = await auth.acceptInvite(
        codeOrMagic: code,
        email: parsed.email,
        password: parsed.password,
      );
      if (session == null) {
        return (status: 404, body: {'error': 'invite_not_found'});
      }
      return (status: 200, body: _sessionBody(session));
    } on ArgumentError {
      return (status: 400, body: {'error': 'code_email_password_required'});
    } on StateError catch (e) {
      if (e.message.contains('seat')) {
        return (status: 403, body: {'error': 'seat_quota_exceeded'});
      }
      return (status: 403, body: {'error': e.message});
    }
  }

  Future<HouseholdSession?> _sessionFromAuth(String? authorization) async {
    if (authorization == null || !authorization.startsWith('Bearer ')) {
      return null;
    }
    final token = authorization.substring('Bearer '.length).trim();
    if (!token.startsWith('hh-')) return null;
    return auth.sessionForToken(token);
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
