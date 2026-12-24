import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/sync_http.dart';

Future<Response> onRequest(RequestContext context) async {
  final store = await connectSyncStoreFromEnv();
  try {
    final catalog = await store.catalog();
    return Response.json(body: catalog.toJson());
  } finally {
    await store.close();
  }
}
