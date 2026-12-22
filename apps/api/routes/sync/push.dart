import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:muru_api/src/sync_store.dart';

/// REQ-SYNC-001 / REQ-AUTH-001 — authenticated, household-scoped sync push
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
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

  final body = await context.request.json() as Map<String, dynamic>;
  final rawRows = body['rows'];
  if (rawRows is! List) {
    return Response.json(statusCode: 400, body: {'error': 'rows_required'});
  }
  if (rawRows.length > maxSyncBatchRows) {
    return Response.json(statusCode: 400, body: {'error': 'batch_too_large'});
  }
  final rows = <SyncRow>[];
  for (var i = 0; i < rawRows.length; i++) {
    final row = SyncRow.fromJson(Map<String, Object?>.from(rawRows[i] as Map));
    if (!auth.rowAllowedForSession(
      session,
      payload: row.payload,
      entityType: row.entityType,
      entityId: row.entityId,
    )) {
      return Response.json(
        statusCode: 403,
        body: {'error': 'household_mismatch'},
      );
    }
    rows.add(row);
  }

  final store = await connectSyncStoreFromEnv();
  try {
    final result = await store.push(rows: rows);
    return Response.json(body: {'accepted': result.accepted});
  } finally {
    await store.close();
  }
}
