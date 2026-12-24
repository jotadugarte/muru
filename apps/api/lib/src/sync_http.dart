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

/// Postgres host. Production must set MURU_PG_HOST. REQ-ARCH-001 / REQ-ARCH-002
String postgresHostFromEnv(
  Map<String, String> env, {
  required bool isProduction,
}) {
  return postgresSettingFromEnv(
    env,
    key: 'MURU_PG_HOST',
    isProduction: isProduction,
    practiceDefault: 'localhost',
  );
}

/// Reads one Postgres env value. Production refuses missing or blank.
/// Blank means trim is empty. The returned password keeps its original spaces.
/// REQ-ARCH-002
String postgresSettingFromEnv(
  Map<String, String> env, {
  required String key,
  required bool isProduction,
  required String practiceDefault,
  bool preserveSecret = false,
}) {
  assert(key.isNotEmpty, 'Postgres env key must be named');
  assert(practiceDefault.isNotEmpty, 'Practice default must be named');
  final raw = env[key] ?? '';
  if (raw.trim().isNotEmpty) {
    return preserveSecret ? raw : raw.trim();
  }
  if (isProduction) {
    throw StateError('$key required');
  }
  assert(practiceDefault.isNotEmpty, 'Practice default must be named');
  return practiceDefault;
}

/// Postgres password. Production refuses missing or blank. REQ-ARCH-002
String postgresPasswordFromEnv(
  Map<String, String> env, {
  required bool isProduction,
}) {
  return postgresSettingFromEnv(
    env,
    key: 'MURU_PG_PASSWORD',
    isProduction: isProduction,
    practiceDefault: 'muru',
    preserveSecret: true,
  );
}

/// Production refuses to start when a required Postgres value is missing.
/// REQ-ARCH-002
void requireProductionPostgresSettings([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  if (!isProductionPgEnv(env)) {
    return;
  }
  postgresHostFromEnv(env, isProduction: true);
  postgresSettingFromEnv(
    env,
    key: 'MURU_PG_DB',
    isProduction: true,
    practiceDefault: 'muru',
  );
  postgresSettingFromEnv(
    env,
    key: 'MURU_PG_USER',
    isProduction: true,
    practiceDefault: 'muru',
  );
  postgresPasswordFromEnv(env, isProduction: true);
}

/// Postgres port. Missing or blank defaults to 5432. REQ-ARCH-002
int postgresPortFromEnv(Map<String, String> env) {
  final raw = (env['MURU_PG_PORT'] ?? '').trim();
  if (raw.isEmpty) {
    return 5432;
  }
  final port = int.parse(raw);
  assert(port > 0, 'Postgres port must be positive');
  return port;
}

/// Shared SyncStore connect from env. REQ-SYNC-001 / REQ-ARCH-002
Future<SyncStore> connectSyncStoreFromEnv({
  Map<String, String>? environment,
  bool? isProduction,
}) {
  final env = environment ?? Platform.environment;
  final production = isProduction ?? isProductionPgEnv(env);
  final sslMode = env['MURU_PG_SSL'] == 'disable'
      ? SslMode.disable
      : SslMode.require;
  final store = SyncStore.connect(
    endpoint: postgresHostFromEnv(env, isProduction: production),
    port: postgresPortFromEnv(env),
    database: postgresSettingFromEnv(
      env,
      key: 'MURU_PG_DB',
      isProduction: production,
      practiceDefault: 'muru',
    ),
    username: postgresSettingFromEnv(
      env,
      key: 'MURU_PG_USER',
      isProduction: production,
      practiceDefault: 'muru',
    ),
    password: postgresPasswordFromEnv(env, isProduction: production),
    sslMode: sslMode,
  );
  return store;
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
