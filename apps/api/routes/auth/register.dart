import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/json_body.dart';

/// REQ-AUTH-002 — household caregiver register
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
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.register(
    email: jsonOptionalString(body, 'email'),
    password: jsonOptionalString(body, 'password'),
  );
  return Response.json(statusCode: result.status, body: result.body);
}
