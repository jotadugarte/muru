import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/json_body.dart';

/// REQ-AUTH-003 — request or complete caregiver password reset
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await readJsonObject(context.request);
  if (body == null) {
    return jsonBadRequest(invalidJsonError);
  }
  if (jsonFieldHasWrongStringType(body, 'token') ||
      jsonFieldHasWrongStringType(body, 'password') ||
      jsonFieldHasWrongStringType(body, 'email')) {
    return jsonBadRequest(invalidBodyError);
  }
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);

  final token = jsonOptionalString(body, 'token');
  if (token != null && token.isNotEmpty) {
    final result = await handlers.resetComplete(
      token: token,
      newPassword: jsonOptionalString(body, 'password'),
    );
    return Response.json(statusCode: result.status, body: result.body);
  }

  final result = await handlers.requestReset(
    email: jsonOptionalString(body, 'email'),
  );
  return Response.json(statusCode: result.status, body: result.body);
}
