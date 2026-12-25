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
  final Map<String, PlanTier> _householdPlanTiers = {};

  final List<String> resetLinksSent = [];
  final List<String> inviteLinksSent = [];
  final List<String> inviteSmsSent = [];

  static const int maxAuthRows = 10000;
  static const int maxTiers = 16;

  final Map<String, _UserRow> _byEmail = {};
  final Map<String, HouseholdSession> _sessions = {};
  final Map<String, _ResetRow> _resets = {};
  final Map<String, _InviteRow> _invites = {};

  int _bound(int length, int cap) => length < cap ? length : cap;

  /// Load users/invites/resets from JSON file when [persistPath] is set.
  Future<void> loadPersisted() async {
    final path = persistPath;
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (!await file.exists()) return;
    final raw = jsonDecode(await file.readAsString());
    if (raw is! Map) return;
    _loadUsers(raw['users']);
    _loadInvites(raw['invites']);
    _loadResets(raw['resets']);
    _loadPlanTiers(raw['planTiers']);
    _loadSessions(raw['sessions']);
  }

  void _loadSessions(Object? sessions) {
    if (sessions is! List) return;
    final limit = _bound(sessions.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final map = Map<String, Object?>.from(sessions[i] as Map);
      final token = '${map['token'] ?? ''}';
      if (token.trim().isEmpty) continue;
      _sessions[token] = HouseholdSession(
        token: token,
        userId: UserId('${map['userId'] ?? ''}'),
        email: EmailAddress('${map['email'] ?? ''}'),
        householdId: HouseholdId('${map['householdId'] ?? ''}'),
        isOwner: map['isOwner'] == true,
      );
    }
  }

  void _loadPlanTiers(Object? raw) {
    if (raw is! Map) return;
    final entries = raw.entries.toList();
    final limit = _bound(entries.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final id = '${entries[i].key}';
      final name = '${entries[i].value}';
      PlanTier? tier;
      for (final value in PlanTier.values) {
        if (value.name == name) tier = value;
      }
      if (tier == null || id.trim().isEmpty) continue;
      _householdPlanTiers[id] = tier;
    }
  }

  void _loadUsers(Object? users) {
    if (users is! List) return;
    final limit = _bound(users.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final map = Map<String, Object?>.from(users[i] as Map);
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

  void _loadInvites(Object? invites) {
    if (invites is! List) return;
    final limit = _bound(invites.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final map = Map<String, Object?>.from(invites[i] as Map);
      final code = InviteCode(map['code']! as String);
      _invites[code.value] = _InviteRow(
        code: code,
        householdId: HouseholdId(map['householdId']! as String),
      );
    }
  }

  void _loadResets(Object? resets) {
    if (resets is! List) return;
    final limit = _bound(resets.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final map = Map<String, Object?>.from(resets[i] as Map);
      _resets[map['token']! as String] = _ResetRow(
        userId: UserId(map['userId']! as String),
        expiresAt: DateTime.parse(map['expiresAt']! as String).toUtc(),
      );
    }
  }

  Future<void> _persist() async {
    final path = persistPath;
    if (path == null || path.isEmpty) return;
    assert(_byEmail.length <= maxAuthRows, 'pre: user cap');
    final payload = {
      'users': _userPayloads(),
      'invites': _invitePayloads(),
      'resets': _resetPayloads(),
      'planTiers': _planTierPayloads(),
      'sessions': _sessionPayloads(),
    };
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(payload));
  }

  Map<String, String> _planTierPayloads() {
    final entries = _householdPlanTiers.entries.toList();
    final limit = _bound(entries.length, maxAuthRows);
    final out = <String, String>{};
    for (var i = 0; i < limit; i++) {
      final entry = entries[i];
      out[entry.key] = entry.value.name;
    }
    return out;
  }

  List<Map<String, Object?>> _sessionPayloads() {
    final sessions = _sessions.values.toList();
    final limit = _bound(sessions.length, maxAuthRows);
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < limit; i++) {
      final session = sessions[i];
      out.add({
        'token': session.token,
        'userId': session.userId.value,
        'email': session.email.value,
        'householdId': session.householdId.value,
        'isOwner': session.isOwner,
      });
    }
    return out;
  }

  List<Map<String, Object?>> _userPayloads() {
    final users = _byEmail.values.toList();
    final limit = _bound(users.length, maxAuthRows);
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < limit; i++) {
      final u = users[i];
      out.add({
        'id': u.id.value,
        'email': u.email.value,
        'hash': u.hash,
        'householdId': u.householdId.value,
        'isOwner': u.isOwner,
      });
    }
    return out;
  }

  List<Map<String, Object?>> _invitePayloads() {
    final invites = _invites.values.toList();
    final limit = _bound(invites.length, maxAuthRows);
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < limit; i++) {
      final inv = invites[i];
      out.add({'code': inv.code.value, 'householdId': inv.householdId.value});
    }
    return out;
  }

  List<Map<String, Object?>> _resetPayloads() {
    final entries = _resets.entries.toList();
    final limit = _bound(entries.length, maxAuthRows);
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < limit; i++) {
      final e = entries[i];
      out.add({
        'token': e.key,
        'userId': e.value.userId.value,
        'expiresAt': e.value.expiresAt.toIso8601String(),
      });
    }
    return out;
  }

  Future<HouseholdSession?> register({
    required EmailAddress email,
    required String password,
    UserId? userId,
    HouseholdId? householdId,
  }) async {
    assert(email.value.isNotEmpty, 'pre: email');
    assert(password.length >= 8, 'pre: password length');
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final key = email.normalized;
    if (_byEmail.containsKey(key)) {
      return null;
    }
    final id = userId ?? UserId('u-${_opaqueId()}');
    final hid = householdId ?? HouseholdId('h-${id.value}');
    final hash = _hasher.hash(password);
    _byEmail[key] = _UserRow(
      id: id,
      email: email,
      hash: hash,
      householdId: hid,
      isOwner: true,
    );
    _householdPlanTiers[hid.value] = PlanTier.free;
    await _persist();
    final session = await _mintSession(id, email, hid);
    assert(session.token.startsWith('hh-'), 'post: hh session');
    assert(_byEmail.containsKey(key), 'post: user stored');
    return session;
  }

  Future<HouseholdSession?> login({
    required EmailAddress email,
    required String password,
  }) async {
    assert(email.value.isNotEmpty, 'pre: email');
    assert(password.isNotEmpty, 'pre: password');
    final row = _byEmail[email.normalized];
    if (row == null) return null;
    if (!_hasher.verify(password, row.hash)) return null;
    final session = await _mintSession(row.id, row.email, row.householdId);
    assert(session.token.startsWith('hh-'), 'post: hh session');
    return session;
  }

  Future<String> requestReset({required EmailAddress email}) async {
    assert(email.value.isNotEmpty, 'pre: email');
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
      assert(_resets.containsKey(token), 'post: reset stored');
    }
    assert(token.isNotEmpty, 'post: token');
    return token;
  }

  Future<HouseholdSession?> completeReset({
    required PasswordResetToken token,
    required String newPassword,
  }) async {
    assert(token.value.isNotEmpty, 'pre: reset token');
    assert(newPassword.length >= 8, 'pre: password length');
    final reset = _resets.remove(token.value);
    if (reset == null) return null;
    if (reset.expiresAt.isBefore(DateTime.now().toUtc())) return null;
    final emailEntry = _userEntryFor(reset.userId);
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
    assert(_byEmail[emailEntry.key]!.hash == hash, 'post: hash updated');
    final session = await _mintSession(updated.id, updated.email, updated.householdId);
    assert(session.token.startsWith('hh-'), 'post: hh session');
    return session;
  }

  MapEntry<String, _UserRow>? _userEntryFor(UserId userId) {
    final entries = _byEmail.entries.toList();
    final limit = _bound(entries.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      if (entries[i].value.id == userId) return entries[i];
    }
    return null;
  }

  /// Assign plan tier for seat limits (catalog-backed). REQ-PLAN-001
  Future<void> assignPlanTier(HouseholdId householdId, PlanTier tier) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    _householdPlanTiers[householdId.value] = tier;
    await _persist();
    assert(_householdPlanTiers[householdId.value] == tier, 'post: tier stored');
  }

  PlanTier planTierFor(HouseholdId householdId) {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    return _householdPlanTiers[householdId.value] ?? PlanTier.free;
  }

  int maxSeatsFor(HouseholdId householdId) {
    final tier = _householdPlanTiers[householdId.value] ?? PlanTier.free;
    final tiers = _catalogProvider().tiers;
    final limit = _bound(tiers.length, maxTiers);
    for (var i = 0; i < limit; i++) {
      if (tiers[i].id == tier.name) return tiers[i].maxSeats;
    }
    return tiers.isEmpty ? 2 : tiers.first.maxSeats;
  }

  UserId? ownerUserIdFor(HouseholdId householdId) {
    final users = _byEmail.values.toList();
    final limit = _bound(users.length, maxAuthRows);
    for (var i = 0; i < limit; i++) {
      final u = users[i];
      if (u.householdId == householdId && u.isOwner) return u.id;
    }
    return null;
  }

  int _memberCount(HouseholdId householdId) {
    final users = _byEmail.values.toList();
    final limit = _bound(users.length, maxAuthRows);
    var count = 0;
    for (var i = 0; i < limit; i++) {
      if (users[i].householdId == householdId) count++;
    }
    return count;
  }

  void _requireOwner(HouseholdSession actor) {
    final actorRow = _byEmail[actor.email.normalized];
    if (actorRow == null ||
        !actorRow.isOwner ||
        actorRow.householdId != actor.householdId) {
      throw StateError('only household owner can invite');
    }
  }

  void _requireSeatHeadroom(HouseholdId householdId, int seats) {
    if (_memberCount(householdId) >= seats) {
      throw StateError('seat quota exceeded');
    }
  }

  Future<void> _deliverInvite({
    required String inviteeContact,
    required String? inviteePhone,
    required String webLink,
  }) async {
    final message = 'Open in browser: $webLink';
    final sendEmail = onSendResetEmail;
    if (sendEmail != null && inviteeContact.contains('@')) {
      await sendEmail(inviteeContact, message);
    }
    final phone = inviteePhone ??
        (!inviteeContact.contains('@') ? inviteeContact : null);
    if (phone == null || phone.isEmpty) return;
    inviteSmsSent.add(phone);
    final sendSms = onSendInviteSms;
    if (sendSms != null) {
      await sendSms(phone, message);
    }
  }

  Future<({String code, String magicToken, String webLink})?> issueInvite({
    required HouseholdSession actor,
    required String inviteeContact,
    String? inviteePhone,
    int? maxSeats,
  }) async {
    assert(inviteeContact.isNotEmpty, 'pre: inviteeContact');
    _requireOwner(actor);
    _requireSeatHeadroom(
      actor.householdId,
      maxSeats ?? maxSeatsFor(actor.householdId),
    );
    final code = InviteCode(_inviteCode());
    _invites[code.value] = _InviteRow(code: code, householdId: actor.householdId);
    final magic = MagicLinkToken('ml-${code.value}');
    final webLink = '$householdWebBaseUrl/invite?token=${magic.value}';
    inviteLinksSent.add(webLink);
    await _deliverInvite(
      inviteeContact: inviteeContact,
      inviteePhone: inviteePhone,
      webLink: webLink,
    );
    await _persist();
    assert(_invites.containsKey(code.value), 'post: invite stored');
    return (code: code.value, magicToken: magic.value, webLink: webLink);
  }

  Future<HouseholdSession?> acceptInvite({
    required InviteCode code,
    required EmailAddress email,
    required String password,
  }) async {
    assert(code.value.isNotEmpty, 'pre: invite code');
    assert(password.length >= 8, 'pre: password length');
    if (password.length < 8) {
      throw ArgumentError('password must be at least 8 characters');
    }
    final invite = _invites[code.value];
    if (invite == null) return null;
    final key = email.normalized;
    if (_byEmail.containsKey(key)) {
      return null; // email taken — keep invite for another attempt
    }
    if (_memberCount(invite.householdId) >= maxSeatsFor(invite.householdId)) {
      throw StateError('seat quota exceeded');
    }
    _invites.remove(code.value);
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
    assert(_byEmail.containsKey(key), 'post: member stored');
    assert(!_invites.containsKey(code.value), 'post: invite consumed');
    final session = await _mintSession(id, email, invite.householdId);
    assert(session.token.startsWith('hh-'), 'post: hh session');
    return session;
  }

  Future<HouseholdSession?> sessionForToken(String token) async {
    return _sessions[token];
  }

  /// Removed member loses household file access. OS-12=A / REQ-DOC-009
  Future<void> detachMember({required EmailAddress email}) async {
    final row = _byEmail[email.normalized];
    if (row == null) return;
    _byEmail[email.normalized] = _UserRow(
      id: row.id,
      email: row.email,
      hash: row.hash,
      householdId: HouseholdId('detached-${row.id.value}'),
      isOwner: false,
    );
    _sessions.removeWhere((_, session) => session.userId == row.id);
    await _persist();
  }

  bool isActiveMember(HouseholdSession session) {
    const max = 10000;
    var n = 0;
    for (final user in _byEmail.values) {
      if (n >= max) break;
      assert(n < max, 'pre: users bounded');
      if (user.id == session.userId) {
        return user.householdId == session.householdId;
      }
      n++;
    }
    return false;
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
    await _persist();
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
  final InviteCode code;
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
      'planTier': auth.planTierFor(session.householdId).name,
      if (ownerId != null) 'ownerUserId': ownerId.value,
    };
  }

  Future<({int status, Map<String, Object?> body})> sessionFromBearer({
    required String? authorization,
  }) async {
    final session = await _sessionFromAuth(authorization);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    return (status: 200, body: _sessionBody(session));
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
      token: PasswordResetToken(token),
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
      final raw = code.startsWith('ml-') ? code.substring(3) : code;
      final session = await auth.acceptInvite(
        code: InviteCode(raw),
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
    final token = authorization.substring('Bearer '.length);
    if (token.trim().isEmpty || !token.startsWith('hh-')) return null;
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
