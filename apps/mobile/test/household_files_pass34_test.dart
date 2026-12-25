import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

void main() {
  test('[REQ-DOC-005] online pet push failure blocks a household file add', () async {
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('push failed');
      },
    );
    final notice = await files.addDocument(
      id: DocumentId('online-add'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [0x25, 0x50, 0x44, 0x46],
      kind: LocalDocKind.petDocument,
    );
    expect(notice, 'Could not confirm household session; retry');
    expect(client.localBytes(DocumentId('online-add')), isNull);
    expect(api.remote, isEmpty);
  });

  test('[REQ-DOC-005] online pet push failure blocks a household file delete', () async {
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final client = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await client.add(
      id: DocumentId('keep-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final files = MobileHouseholdScreenFiles(
      client,
      beforeWrite: () async {
        throw StateError('push failed');
      },
    );
    final notice = await files.deleteDocument(DocumentId('keep-del'));
    expect(notice, 'Could not confirm household session; retry');
    expect(api.remote.containsKey('keep-del'), isTrue);
  });

  test('[REQ-SAL-005] Salud refresh marks a lab missing when another device deleted the PDF',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    await controller.addLab();
    final lab = controller.labs.forPet(PetId('pet-sc')).single;
    expect(lab.attachmentId, isNotNull);
    final id = lab.attachmentId!;
    await files.refreshListed();
    await api.delete(id);
    await files.refreshListed();
    await controller.markLabsMissingWhenFileGone();
    final after = controller.labs.forPet(PetId('pet-sc')).single;
    expect(after.attachmentMissing, isTrue);
    expect(after.attachmentId, isNull);
  });

  testWidgets('[REQ-SAL-005] opening Salud after a remote lab PDF delete shows missing',
      (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final files = HouseholdFileMobileClient(
      api: api,
      store: store,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await controller.ensurePet(archived: false);
    await controller.addHealthDoc();
    await controller.addLab();
    final id = controller.labs.forPet(PetId('pet-sc')).single.attachmentId!;
    await files.refreshListed();
    await api.delete(id);
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    await tester.pumpAndSettle();
    await tester.pump();
    expect(
      controller.labs.forPet(PetId('pet-sc')).single.attachmentMissing,
      isTrue,
    );
    await tester.scrollUntilVisible(
      find.text('Lab attachment missing'),
      80,
    );
    expect(find.text('Lab attachment missing'), findsOneWidget);
  });
}
