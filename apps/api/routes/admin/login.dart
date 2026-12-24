import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/admin_http.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:muru_api/src/sync_store.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await context.request.json() as Map<String, dynamic>;
  final store = await _store();
  try {
    final handlers = AdminHttpHandlers(
      auth: store.adminAuth,
      catalog: store.planCatalog,
    );
    final result = await handlers.login(
      email: body['email'] as String?,
      password: body['password'] as String?,
    );
    return Response.json(statusCode: result.status, body: result.body);
  } finally {
    await store.close();
  }
}

Future<SyncStore> _store() {
  return connectSyncStoreFromEnv();
}
