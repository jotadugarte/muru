import 'dart:io';

import 'package:postgres/postgres.dart';

import 'household_auth.dart';
import 'sync_store.dart';

/// Hard cap for sync push/pull batches. REQ-SYNC-001
const int maxSyncBatchRows = 1000;

/// Shared SyncStore connect from env. REQ-SYNC-001
Future<SyncStore> connectSyncStoreFromEnv() {
  return SyncStore.connect(
    endpoint: Platform.environment['MURU_PG_HOST'] ?? 'localhost',
    port: int.parse(Platform.environment['MURU_PG_PORT'] ?? '5432'),
    database: Platform.environment['MURU_PG_DB'] ?? 'muru',
    username: Platform.environment['MURU_PG_USER'] ?? 'muru',
    password: Platform.environment['MURU_PG_PASSWORD'] ?? 'muru',
    sslMode: Platform.environment['MURU_PG_SSL'] == 'disable'
        ? SslMode.disable
        : SslMode.require,
  );
}

/// Requires Bearer household session (hh-…). REQ-AUTH-001
Future<HouseholdSession?> requireHouseholdBearer({
  required HouseholdAuthMemory auth,
  required String? authorizationHeader,
}) async {
  if (authorizationHeader == null || !authorizationHeader.startsWith('Bearer ')) {
    return null;
  }
  final token = authorizationHeader.substring('Bearer '.length).trim();
  if (token.isEmpty || !token.startsWith('hh-')) {
    return null;
  }
  return auth.sessionForToken(token);
}
