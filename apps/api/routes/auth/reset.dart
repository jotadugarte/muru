import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// REQ-AUTH-003 — request or complete caregiver password reset
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await context.request.json() as Map<String, dynamic>;
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);

  // Complete when token+password present; otherwise request-reset by email.
  if (body.containsKey('token') || body.containsKey('password')) {
    final result = await handlers.resetComplete(
      token: body['token'] as String?,
      newPassword: body['password'] as String?,
    );
    return Response.json(statusCode: result.status, body: result.body);
  }

  final result = await handlers.requestReset(email: body['email'] as String?);
  return Response.json(statusCode: result.status, body: result.body);
}
