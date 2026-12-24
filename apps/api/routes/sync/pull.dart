import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:muru_api/src/sync_store.dart';

/// REQ-SYNC-001 / REQ-AUTH-001 — authenticated, household-scoped sync pull
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final auth = context.read<HouseholdAuthMemory>();
  final session = await requireHouseholdBearer(
    auth: auth,
    authorizationHeader: context.request.headers['authorization'],
  );
  if (session == null) {
    return Response.json(statusCode: 401, body: {'error': 'unauthorized'});
  }

  final after = int.tryParse(
        context.request.uri.queryParameters['afterRevision'] ?? '0',
      ) ??
      0;

  final store = await connectSyncStoreFromEnv();
  try {
    final result = await store.pull(
      afterRevision: after,
      householdId: session.householdId,
    );
    final limit = result.rows.length < maxSyncBatchRows
        ? result.rows.length
        : maxSyncBatchRows;
    final filtered = <SyncRow>[];
    for (var i = 0; i < limit; i++) {
      final row = result.rows[i];
      if (auth.rowAllowedForSession(
        session,
        payload: row.payload,
        entityType: row.entityType,
        entityId: row.entityId,
      )) {
        filtered.add(row);
      }
    }
    final jsonRows = <Map<String, Object?>>[];
    for (var i = 0; i < filtered.length; i++) {
      jsonRows.add(filtered[i].toJson());
    }
    return Response.json(
      body: {
        'rows': jsonRows,
        'serverRevision': result.serverRevision,
      },
    );
  } finally {
    await store.close();
  }
}
