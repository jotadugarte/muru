import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

/// REQ-WEB-001 / REQ-DOC-005
void main() {
  late FakeHouseholdFileApi api;
  late HouseholdWebFileClient client;

  setUp(() {
    api = FakeHouseholdFileApi();
    client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
  });

  test('[REQ-DOC-005] lists household files', () async {
    api.remote['d1'] = const [1, 2, 3];
    client.rememberListed(DocumentId('d1'), PetId('luna'));
    expect(client.list(PetId('luna')).single.value, 'd1');
  });

  test('[REQ-DOC-005] refresh loads files uploaded on another device', () async {
    await api.upload(
      id: DocumentId('d-other'),
      bytes: const [7, 7, 7],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    await client.refreshListed();
    expect(client.listedIds.map((id) => id.value), contains('d-other'));
    expect(client.list(PetId('luna')).map((id) => id.value), contains('d-other'));
  });

  test('[REQ-DOC-005] open always downloads from the server; no durable browser copy',
      () async {
    api.remote['d1'] = const [4, 5, 6];
    final opened = await client.open(DocumentId('d1'));
    expect(opened, const [4, 5, 6]);
    expect(client.hasDurableCopy(DocumentId('d1')), isFalse);
  });

  test('[REQ-WEB-001] open missing file becomes a notice instead of throwing', () async {
    final opened = await client.open(DocumentId('missing-web'));
    expect(opened, isNull);
    expect(client.error, isNotNull);
  });

  test('[REQ-WEB-001] web list helpers have a hard upper bound', () {
    final src = File('lib/household_web_files.dart').readAsStringSync();
    String slice(String start, String end) {
      final a = src.indexOf(start);
      final b = src.indexOf(end, a + start.length);
      expect(a, greaterThanOrEqualTo(0));
      expect(b, greaterThan(a));
      return src.substring(a, b);
    }

    expect(slice('PetId? petOf(DocumentId id) {', 'MimeType mimeOf'), contains('if (n >= max) break;'));
    expect(slice('MimeType mimeOf(DocumentId id) {', 'List<DocumentId> list'), contains('if (n >= max) break;'));
    expect(slice('List<DocumentId> list(PetId petId) {', 'bool hasDurableCopy'), contains('if (n >= max) break;'));
  });

  test('[REQ-WEB-001] add delete replace require internet and show error+retry', () async {
    client.online = false;
    await client.add(
      id: DocumentId('d2'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3],
    );
    expect(api.remote.containsKey('d2'), isFalse);
    expect(client.error, isNotNull);
    expect(client.canRetry, isTrue);

    client.online = true;
    await client.retry();
    expect(api.remote['d2'], const [1, 2, 3]);

    client.online = false;
    await client.delete(DocumentId('d2'));
    expect(api.remote.containsKey('d2'), isTrue);
    expect(client.error, isNotNull);
  });

  test('[REQ-DOC-005] archived pet is view-only', () async {
    api.remote['d1'] = const [1];
    client.archived = true;
    await client.add(
      id: DocumentId('d3'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2],
    );
    expect(api.remote.containsKey('d3'), isFalse);
    expect(client.error, contains('view'));
    final opened = await client.open(DocumentId('d1'));
    expect(opened, const [1]);
  });

  test('[REQ-DOC-006] HEIC fallback upload error becomes a notice', () async {
    api.failNextUpload = true;
    client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FailingHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('heic1'),
      petId: PetId('luna'),
      mimeType: MimeType.heic,
      bytes: const [1, 2, 3],
    );
    expect(client.error, isNotNull);
    expect(api.remote.containsKey('heic1'), isFalse);
  });

  test('[REQ-WEB-001] refreshListed network error becomes a notice', () async {
    api.failNextList = true;
    await client.refreshListed();
    expect(client.error, isNotNull);
  });

  test('[REQ-DOC-007] web oversize notice uses the catalog cap', () async {
    client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(40),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('big'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: List<int>.filled(41, 1),
    );
    expect(client.error, isNot(contains('10 MB')));
    expect(client.error, contains('40'));
  });

  test('[REQ-WEB-001] web add keeps a health vault kind on the household store', () async {
    await client.add(
      id: DocumentId('health-web'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.health,
    );
    expect(api.remoteKinds['health-web'], LocalDocKind.health);
  });
}
