import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_domain/muru_domain.dart';

import 'index.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = await householdFileHandlers(auth);
  final header = context.request.headers['authorization'] ?? '';
  final token =
      header.startsWith('Bearer ') ? header.substring('Bearer '.length) : null;
  if (id.trim().isEmpty) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'invalid_id'},
    );
  }
  final documentId = DocumentId(id);
  if (context.request.method == HttpMethod.get) {
    final result = await handlers.download(
      bearerToken: token,
      documentId: documentId,
    );
    if (result.status != 200 || result.bytes == null) {
      return Response.json(statusCode: result.status, body: result.body);
    }
    return Response.bytes(
      body: result.bytes!,
      headers: {
        'content-type': 'application/octet-stream',
        'x-muru-mime': '${result.body['mimeType']}',
      },
    );
  }
  if (context.request.method == HttpMethod.delete) {
    final result = await handlers.delete(
      bearerToken: token,
      documentId: documentId,
    );
    return Response.json(statusCode: result.status, body: result.body);
  }
  return Response(statusCode: HttpStatus.methodNotAllowed);
}
