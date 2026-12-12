import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:postgres/postgres.dart';

Future<Response> onRequest(RequestContext context) async {
  final store = await SyncStore.connect(
    endpoint: Platform.environment['MURU_PG_HOST'] ?? 'localhost',
    port: int.parse(Platform.environment['MURU_PG_PORT'] ?? '5432'),
    database: Platform.environment['MURU_PG_DB'] ?? 'muru',
    username: Platform.environment['MURU_PG_USER'] ?? 'muru',
    password: Platform.environment['MURU_PG_PASSWORD'] ?? 'muru',
    sslMode: Platform.environment['MURU_PG_SSL'] == 'disable'
        ? SslMode.disable
        : SslMode.require,
  );
  try {
    final catalog = await store.catalog();
    return Response.json(body: catalog.toJson());
  } finally {
    await store.close();
  }
}
