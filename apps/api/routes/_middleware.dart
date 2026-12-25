import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

HouseholdAuthMemory? _householdAuthStore;
Future<HouseholdAuthMemory>? _householdAuthReady;

/// Process-wide caregiver auth (file-backed when MURU_HOUSEHOLD_AUTH_FILE set).
/// Awaits durable load before first use so restart races cannot serve empty maps.
Future<HouseholdAuthMemory> ensureHouseholdAuthStore() {
  final pending = _householdAuthReady;
  if (pending != null) return pending;
  final future = () async {
    final existing = _householdAuthStore;
    if (existing != null) return existing;
    final webBase =
        Platform.environment['MURU_HOUSEHOLD_WEB_BASE'] ??
        'https://household.muru.app';
    final persist = Platform.environment['MURU_HOUSEHOLD_AUTH_FILE'];
    final store = HouseholdAuthMemory(
      householdWebBaseUrl: webBase,
      persistPath: persist,
      onSendResetEmail: (to, link) => deliverHouseholdSend(
        channel: 'MAIL',
        to: to,
        link: link,
      ),
      onSendInviteSms: (to, link) => deliverHouseholdSend(
        channel: 'SMS',
        to: to,
        link: link,
      ),
    );
    await store.loadPersisted();
    _householdAuthStore = store;
    return store;
  }();
  _householdAuthReady = future;
  return future;
}

/// Sync accessor for tests that already warm the store.
HouseholdAuthMemory get householdAuthStore {
  final store = _householdAuthStore;
  if (store == null) {
    throw StateError(
      'household auth store not ready — await ensureHouseholdAuthStore',
    );
  }
  return store;
}

/// Default allowlist for household web + local ops. Override with MURU_CORS_ORIGINS.
const _defaultCorsOrigins = <String>[
  'https://household.muru.app',
  'http://localhost:8080',
  'http://localhost:3000',
  'http://127.0.0.1:8080',
];

/// CORS for Flutter Web + household auth DI. REQ-ADMIN-001 / REQ-AUTH-002
Handler middleware(Handler handler) {
  return (context) async {
    final store = await ensureHouseholdAuthStore();
    final withAuth = handler.use(
      provider<HouseholdAuthMemory>((_) => store),
    );
    if (context.request.method == HttpMethod.options) {
      return Response(
        statusCode: 204,
        headers: _corsHeaders(context.request.headers['origin']),
      );
    }
    final response = await withAuth(context);
    return response.copyWith(
      headers: {
        ...response.headers,
        ..._corsHeaders(context.request.headers['origin']),
      },
    );
  };
}

Map<String, String> _corsHeaders(String? origin) {
  final allowed = _resolveAllowedOrigin(origin);
  return {
    'Access-Control-Allow-Origin': allowed,
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
  };
}

String _resolveAllowedOrigin(String? origin) {
  final fromEnv = Platform.environment['MURU_CORS_ORIGINS'];
  final allowlist = (fromEnv == null || fromEnv.trim().isEmpty)
      ? _defaultCorsOrigins
      : fromEnv
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
  if (allowlist.contains('*')) return '*';
  if (origin != null && allowlist.contains(origin)) return origin;
  return allowlist.first;
}

/// Logs only attempt plus success or failure. REQ-AUTH-003 / REQ-INV-001
/// [environment] defaults to the process environment. Tests pass a map.
Future<void> deliverHouseholdSend({
  required String channel,
  required String to,
  required String link,
  Map<String, String>? environment,
}) async {
  assert(channel == 'MAIL' || channel == 'SMS', 'pre: send channel');
  assert(to.isNotEmpty, 'pre: destination present');
  assert(link.isNotEmpty, 'pre: link present');
  stderr.writeln('MURU_HOUSEHOLD_$channel attempt');
  try {
    await _writePracticeDelivery(
      channel: channel,
      to: to,
      link: link,
      environment: environment ?? Platform.environment,
    );
    stderr.writeln('MURU_HOUSEHOLD_$channel success');
  } on Object {
    stderr.writeln('MURU_HOUSEHOLD_$channel failure');
  }
}

/// Local/test practice mailbox. Never used in production. REQ-AUTH-003
Future<void> _writePracticeDelivery({
  required String channel,
  required String to,
  required String link,
  required Map<String, String> environment,
}) async {
  final env = environment;
  final mode = (env['MURU_ENV'] ?? '').trim().toLowerCase();
  if (mode != 'local' && mode != 'test') {
    return;
  }
  final path = (env['MURU_HOUSEHOLD_PRACTICE_MAIL_FILE'] ?? '').trim();
  if (path.isEmpty) {
    return;
  }
  assert(path.isNotEmpty, 'pre: practice file path');
  final file = File(path);
  await file.writeAsString(
    '$channel $to $link\n',
    mode: FileMode.append,
    flush: true,
  );
}
