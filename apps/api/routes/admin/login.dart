import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/admin_http.dart';
import 'package:muru_api/src/json_body.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:muru_api/src/sync_store.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await readJsonObject(context.request);
  if (body == null) {
    return jsonBadRequest(invalidJsonError);
  }
  if (jsonFieldHasWrongStringType(body, 'email') ||
      jsonFieldHasWrongStringType(body, 'password')) {
    return jsonBadRequest(invalidBodyError);
  }
  final store = await _store();
  try {
    final handlers = AdminHttpHandlers(
      auth: store.adminAuth,
      catalog: store.planCatalog,
    );
    final result = await handlers.login(
      email: jsonOptionalString(body, 'email'),
      password: jsonOptionalString(body, 'password'),
    );
    return Response.json(statusCode: result.status, body: result.body);
  } finally {
    await store.close();
  }
}

Future<SyncStore> _store() {
  return connectSyncStoreFromEnv();
}
