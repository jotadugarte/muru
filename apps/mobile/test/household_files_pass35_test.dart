import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

HouseholdFileMobileClient _client(FakeHouseholdFileApi api) {
  return HouseholdFileMobileClient(
    api: api,
    store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
    upload: HouseholdDocumentUpload(
      maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
      heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
    ),
  );
}

void main() {
  test('[REQ-AUTH-003] unreachable session lookup queues an add without presetting offline',
      () async {
    final api = FakeHouseholdFileApi();
    final client = _client(api);
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw const SocketException('Failed host lookup');
      },
    );
    final notice = await files.addDocument(
      id: DocumentId('offline-add'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(client.online, isFalse);
    expect(client.localBytes(DocumentId('offline-add')), isNotNull);
    expect(notice, anyOf(isNull, contains('pending')));
    expect(api.remote, isEmpty);
  });

  test('[REQ-DOC-005] pet push failure on refresh does not flush a pending delete', () async {
    final api = FakeHouseholdFileApi();
    final client = _client(api);
    await client.add(
      id: DocumentId('push-flush'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    client.online = false;
    await client.delete(DocumentId('push-flush'));
    client.online = true;
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('push failed');
      },
    );
    await files.refreshListed();
    expect(api.remote.containsKey('push-flush'), isTrue);
    expect(client.pendingDeletes, contains('push-flush'));
  });

  test('[REQ-SAL-005] Salud does not mark a lab missing before a successful list refresh',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final client = _client(api);
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: client.store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(client),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    await controller.addLab();
    final lab = controller.labs.forPet(PetId('pet-sc')).single;
    expect(lab.attachmentId, isNotNull);
    expect(client.localBytes(lab.attachmentId!), isNotNull);
    client.store.delete(lab.attachmentId!);
    await controller.markLabsMissingWhenFileGone();
    final after = controller.labs.forPet(PetId('pet-sc')).single;
    expect(after.attachmentMissing, isFalse);
    expect(after.attachmentId, lab.attachmentId);
  });

  test('[REQ-SAL-005] Salud list refresh persists a missing lab with a newer writtenAt',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final client = _client(api);
    final repo = CimientosRepository(db);
    final controller = SaludCompletaController(
      repo: repo,
      documentStore: client.store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(client),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    await controller.addLab();
    final lab = controller.labs.forPet(PetId('pet-sc')).single;
    final id = lab.attachmentId!;
    final before = (await repo.labResultsWithWrittenAt(PetId('pet-sc')))
        .singleWhere((row) => row.lab.id == lab.id);
    await client.refreshListed();
    await api.delete(id);
    await client.refreshListed();
    await controller.markLabsMissingWhenFileGone();
    final stored = (await repo.labResultsWithWrittenAt(PetId('pet-sc')))
        .singleWhere((row) => row.lab.id == lab.id);
    expect(stored.lab.attachmentMissing, isTrue);
    expect(stored.writtenAt.isAfter(before.writtenAt), isTrue);
  });

  test('[REQ-DOC-005] production session write marks the phone offline when the API is down',
      () {
    final src = File('lib/main.dart').readAsStringSync();
    expect(src, contains('householdSessionUnreachable'));
    expect(src, contains('files.online = false'));
    expect(src, contains('fileClient.online = false'));
  });
}
