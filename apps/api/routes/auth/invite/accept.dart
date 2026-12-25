import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/json_body.dart';

/// REQ-INV-001 / D3-8=A — accept invite via code or ml- magic token
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await readJsonObject(context.request);
  if (body == null) {
    return jsonBadRequest(invalidJsonError);
  }
  if (jsonFieldHasWrongStringType(body, 'code') ||
      jsonFieldHasWrongStringType(body, 'token') ||
      jsonFieldHasWrongStringType(body, 'email') ||
      jsonFieldHasWrongStringType(body, 'password')) {
    return jsonBadRequest(invalidBodyError);
  }
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.acceptInvite(
    code: jsonOptionalString(body, 'code') ?? jsonOptionalString(body, 'token'),
    email: jsonOptionalString(body, 'email'),
    password: jsonOptionalString(body, 'password'),
  );
  return Response.json(statusCode: result.status, body: result.body);
}
