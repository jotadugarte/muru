import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/json_body.dart';

/// REQ-INV-001 / D3-8=A — owner issues invite (API-backed for multi-device web)
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await readJsonObject(context.request);
  if (body == null) {
    return jsonBadRequest(invalidJsonError);
  }
  if (jsonFieldHasWrongStringType(body, 'inviteeContact') ||
      jsonFieldHasWrongStringType(body, 'inviteePhone')) {
    return jsonBadRequest(invalidBodyError);
  }
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.issueInvite(
    authorization: context.request.headers['authorization'],
    inviteeContact: jsonOptionalString(body, 'inviteeContact'),
    inviteePhone: jsonOptionalString(body, 'inviteePhone'),
  );
  return Response.json(statusCode: result.status, body: result.body);
}
