import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/household_files.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:muru_api/src/production_heic_converter.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';

HouseholdFileHandlers? _handlers;

Future<HouseholdFileHandlers> householdFileHandlers(
  HouseholdAuthMemory auth,
) async {
  final existing = _handlers;
  if (existing != null) return existing;
  final dir = objectStoreDirFromEnv(Platform.environment);
  final store = await SyncStore.connect(
    endpoint: Platform.environment['MURU_PG_HOST'] ?? 'localhost',
    port: int.parse(Platform.environment['MURU_PG_PORT'] ?? '5432'),
    database: Platform.environment['MURU_PG_DB'] ?? 'muru',
    username: Platform.environment['MURU_PG_USER'] ?? 'muru',
    password: Platform.environment['MURU_PG_PASSWORD'] ?? 'muru',
    sslMode: Platform.environment['MURU_PG_SSL'] == 'disable'
        ? SslMode.disable
        : SslMode.require,
  );
  final created = HouseholdFileHandlers(
    auth: auth,
    catalog: store.planCatalog,
    objects: FileObjectStore(Directory(dir)),
    heicConverter: ProductionHeicConverter(),
    metaStore: store.householdFiles,
    syncStore: store,
  );
  _handlers = created;
  return created;
}

Future<Response> onRequest(RequestContext context) async {
  final auth = context.read<HouseholdAuthMemory>();
  final handlers = await householdFileHandlers(auth);
  final token = _bearerToken(context.request.headers['authorization'] ?? '');
  if (context.request.method == HttpMethod.get) {
    final listed = await handlers.list(bearerToken: token);
    return Response.json(statusCode: listed.status, body: listed.body);
  }
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final session = token == null || token.isEmpty
      ? null
      : await auth.sessionForToken(token);
  if (session == null || !auth.isActiveMember(session)) {
    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: {'error': 'unauthorized'},
    );
  }
  return _uploadHouseholdFile(context, handlers, token);
}

String? _bearerToken(String header) {
  if (!header.startsWith('Bearer ')) return null;
  return header.substring('Bearer '.length);
}

Future<Response> _uploadHouseholdFile(
  RequestContext context,
  HouseholdFileHandlers handlers,
  String? token,
) async {
  final parsed = parseHouseholdFileUploadBody(await context.request.body());
  if (parsed.status != 200) {
    return Response.json(statusCode: parsed.status, body: parsed.body);
  }
  return _uploadParsed(handlers, token, parsed.body);
}

Future<Response> _uploadParsed(
  HouseholdFileHandlers handlers,
  String? token,
  Map<String, Object?> body,
) async {
  final documentRaw = '${body['documentId'] ?? ''}';
  final petRaw = '${body['petId'] ?? ''}';
  if (documentRaw.trim().isEmpty || petRaw.trim().isEmpty) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'invalid_id'},
    );
  }
  final mime = _parsedMime(body);
  if (mime == null) {
    return Response.json(
      statusCode: HttpStatus.unsupportedMediaType,
      body: {'error': 'unsupported_type'},
    );
  }
  final result = await handlers.upload(
    bearerToken: token,
    documentId: DocumentId(documentRaw),
    petId: PetId(petRaw),
    mimeType: mime,
    bytes: body['bytes'] as List<int>? ?? const <int>[],
    archived: body['archived'] == true,
    kind: householdFileKind('${body['kind'] ?? 'petDocument'}'),
    retry: body['retry'] == true,
  );
  return Response.json(statusCode: result.status, body: result.body);
}

MimeType? _parsedMime(Map<String, Object?> body) {
  try {
    return MimeType.fromWire('${body['mimeType'] ?? ''}');
  } on UnsupportedDocumentTypeException {
    return null;
  }
}
