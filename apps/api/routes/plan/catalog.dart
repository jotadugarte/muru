import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/plan_catalog.dart';

Response onRequest(RequestContext context) {
  final catalog = PlanCatalogService.defaultCatalog();
  return Response.json(body: catalog.toJson());
}
