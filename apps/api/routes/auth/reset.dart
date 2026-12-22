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

  final token = body['token'] as String?;
  if (token != null && token.isNotEmpty) {
    final result = await handlers.resetComplete(
      token: token,
      newPassword: body['password'] as String?,
    );
    return Response.json(statusCode: result.status, body: result.body);
  }

  final result = await handlers.requestReset(email: body['email'] as String?);
  return Response.json(statusCode: result.status, body: result.body);
}
