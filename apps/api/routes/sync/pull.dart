import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/sync_http.dart';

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
    final result = await store.pull(afterRevision: after);
    final filtered = [
      for (final row in result.rows)
        if (auth.rowAllowedForSession(
          session,
          payload: row.payload,
          entityType: row.entityType,
          entityId: row.entityId,
        ))
          row,
    ];
    return Response.json(
      body: {
        'rows': [for (final row in filtered) row.toJson()],
        'serverRevision': result.serverRevision,
      },
    );
  } finally {
    await store.close();
  }
}
