import 'dart:io';

import 'package:postgres/postgres.dart';

import 'household_auth.dart';
import 'sync_store.dart';

/// Hard cap for sync push/pull batches. REQ-SYNC-001
const int maxSyncBatchRows = 1000;

/// True unless MURU_ENV is local or test. REQ-ARCH-001
bool isProductionPgEnv(Map<String, String> env) {
  final mode = (env['MURU_ENV'] ?? '').trim().toLowerCase();
  if (mode == 'local' || mode == 'test') {
    return false;
  }
  return true;
}

/// Postgres host. Production must set MURU_PG_HOST. REQ-ARCH-001
String postgresHostFromEnv(
  Map<String, String> env, {
  required bool isProduction,
}) {
  final host = (env['MURU_PG_HOST'] ?? '').trim();
  if (host.isNotEmpty) {
    return host;
  }
  if (isProduction) {
    throw StateError('MURU_PG_HOST required');
  }
  return 'localhost';
}

/// Shared SyncStore connect from env. REQ-SYNC-001 / REQ-ARCH-001
Future<SyncStore> connectSyncStoreFromEnv({
  Map<String, String>? environment,
  bool? isProduction,
}) {
  final env = environment ?? Platform.environment;
  final production = isProduction ?? isProductionPgEnv(env);
  final sslMode = env['MURU_PG_SSL'] == 'disable'
      ? SslMode.disable
      : SslMode.require;
  return SyncStore.connect(
    endpoint: postgresHostFromEnv(env, isProduction: production),
    port: int.parse(env['MURU_PG_PORT'] ?? '5432'),
    database: env['MURU_PG_DB'] ?? 'muru',
    username: env['MURU_PG_USER'] ?? 'muru',
    password: env['MURU_PG_PASSWORD'] ?? 'muru',
    sslMode: sslMode,
  );
}

/// Requires Bearer household session (hh-…). REQ-AUTH-001
Future<HouseholdSession?> requireHouseholdBearer({
  required HouseholdAuthMemory auth,
  required String? authorizationHeader,
}) async {
  if (authorizationHeader == null ||
      !authorizationHeader.startsWith('Bearer ')) {
    return null;
  }
  final token = authorizationHeader.substring('Bearer '.length).trim();
  if (token.isEmpty || !token.startsWith('hh-')) {
    return null;
  }
  return auth.sessionForToken(token);
}
