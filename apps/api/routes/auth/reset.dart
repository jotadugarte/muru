import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// REQ-AUTH-003 — complete caregiver password reset
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await context.request.json() as Map<String, dynamic>;
  final auth = context.read<HouseholdAuthMemory?>() ?? HouseholdAuthMemory();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.resetComplete(
    token: body['token'] as String?,
    newPassword: body['password'] as String?,
  );
  return Response.json(statusCode: result.status, body: result.body);
}
