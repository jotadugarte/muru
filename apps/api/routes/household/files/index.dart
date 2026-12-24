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
  final header = context.request.headers['authorization'] ?? '';
  final token =
      header.startsWith('Bearer ') ? header.substring('Bearer '.length) : null;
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
  final parsed = parseHouseholdFileUploadBody(await context.request.body());
  if (parsed.status != 200) {
    return Response.json(statusCode: parsed.status, body: parsed.body);
  }
  final body = parsed.body;
  final bytes = body['bytes'] as List<int>? ?? const <int>[];
  final documentRaw = '${body['documentId'] ?? ''}';
  final petRaw = '${body['petId'] ?? ''}';
  if (documentRaw.trim().isEmpty || petRaw.trim().isEmpty) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'invalid_id'},
    );
  }
  late final MimeType mimeType;
  try {
    mimeType = MimeType.fromWire('${body['mimeType'] ?? ''}');
  } on UnsupportedDocumentTypeException {
    return Response.json(
      statusCode: HttpStatus.unsupportedMediaType,
      body: {'error': 'unsupported_type'},
    );
  }
  final kind = householdFileKind('${body['kind'] ?? 'petDocument'}');
  final result = await handlers.upload(
    bearerToken: token,
    documentId: DocumentId(documentRaw),
    petId: PetId(petRaw),
    mimeType: mimeType,
    bytes: bytes,
    archived: body['archived'] == true,
    kind: kind,
    retry: body['retry'] == true,
  );
  return Response.json(statusCode: result.status, body: result.body);
}
