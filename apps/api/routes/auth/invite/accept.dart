import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// REQ-INV-001 / D3-8=A — accept invite via code or ml- magic token
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final body = await context.request.json() as Map<String, dynamic>;
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = HouseholdHttpHandlers(auth);
  final result = await handlers.acceptInvite(
    code: body['code'] as String? ?? body['token'] as String?,
    email: body['email'] as String?,
    password: body['password'] as String?,
  );
  return Response.json(statusCode: result.status, body: result.body);
}
