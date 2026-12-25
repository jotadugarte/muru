import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/admin_http.dart';
import 'package:muru_api/src/json_body.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:muru_api/src/sync_store.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.put) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final authHeader = context.request.headers['authorization'] ?? '';
  final token = authHeader.startsWith('Bearer ')
      ? authHeader.substring('Bearer '.length)
      : null;
  final body = await readJsonObject(context.request);
  if (body == null) {
    return jsonBadRequest(invalidJsonError);
  }
  if (body['maxSeats'] is! int ||
      body['maxLocalDocumentBytes'] is! int ||
      body['maxPets'] is! int ||
      body['features'] is! Map) {
    return jsonBadRequest(invalidBodyError);
  }
  final store = await _store();
  try {
    final handlers = AdminHttpHandlers(
      auth: store.adminAuth,
      catalog: store.planCatalog,
    );
    final result = await handlers.updateTier(
      bearerToken: token,
      tierId: id,
      body: body,
    );
    return Response.json(statusCode: result.status, body: result.body);
  } finally {
    await store.close();
  }
}

Future<SyncStore> _store() {
  return connectSyncStoreFromEnv();
}
