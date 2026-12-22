import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// REQ-INV-001 / D3-8=A — owner issues invite (API-backed for multi-device web)
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await context.request.json() as Map<String, dynamic>;
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.issueInvite(
    authorization: context.request.headers['authorization'],
    inviteeContact: body['inviteeContact'] as String?,
    inviteePhone: body['inviteePhone'] as String?,
  );
  return Response.json(statusCode: result.status, body: result.body);
}
