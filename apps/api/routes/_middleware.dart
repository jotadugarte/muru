import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

HouseholdAuthMemory? _householdAuthStore;

/// Process-wide caregiver auth (file-backed when MURU_HOUSEHOLD_AUTH_FILE set).
HouseholdAuthMemory get householdAuthStore {
  final existing = _householdAuthStore;
  if (existing != null) return existing;
  final webBase = Platform.environment['MURU_HOUSEHOLD_WEB_BASE'] ??
      'https://household.muru.app';
  final persist = Platform.environment['MURU_HOUSEHOLD_AUTH_FILE'];
  final store = HouseholdAuthMemory(
    householdWebBaseUrl: webBase,
    persistPath: persist,
    onSendResetEmail: (to, link) async {
      // Ops sink: durable logs until a real email provider is wired.
      stderr.writeln('MURU_HOUSEHOLD_MAIL to=$to link=$link');
    },
  );
  // Best-effort sync load; async load also kicked below.
  _householdAuthStore = store;
  store.loadPersisted().then((_) {});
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
  final withAuth = handler.use(
    provider<HouseholdAuthMemory>((_) => householdAuthStore),
  );
  return (context) async {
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
    'Access-Control-Allow-Methods': 'GET, POST, PUT, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
  };
}

String _resolveAllowedOrigin(String? origin) {
  final fromEnv = Platform.environment['MURU_CORS_ORIGINS'];
  final allowlist = (fromEnv == null || fromEnv.trim().isEmpty)
      ? _defaultCorsOrigins
      : fromEnv.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  if (allowlist.contains('*')) return '*';
  if (origin != null && allowlist.contains(origin)) return origin;
  return allowlist.first;
}
