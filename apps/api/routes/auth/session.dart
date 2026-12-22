import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// REQ-AUTH-001 — signed-in household session, including plan tier
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.sessionFromBearer(
    authorization: context.request.headers['authorization'],
  );
  return Response.json(statusCode: result.status, body: result.body);
}
