import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-SAL-005] marking a lab attachment missing advances lab writtenAt',
      () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    final older = DateTime.utc(2026, 12, 3);
    await repo.saveLabResult(
      LabResult(
        id: LabResultId('lab-clock'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: older,
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
        attachmentId: DocumentId('pdf-clock'),
      ),
      writtenAt: older,
    );
    await repo.deleteLocalDocumentMeta(DocumentId('pdf-clock'));
    final row = (await repo.labResultsWithWrittenAt(PetId('pet1')))
        .singleWhere((item) => item.lab.id.value == 'lab-clock');
    expect(row.lab.attachmentMissing, isTrue);
    expect(row.writtenAt.isAfter(older), isTrue);
    await db.close();
  });

  test('[REQ-SYNC-001] omitted synced document path is stored empty, not a cache sentinel',
      () async {
    final db = MuruDatabase.memory();
    final repo = CimientosRepository(db);
    await repo.upsertSyncEntity(
      entityType: 'local_document_meta',
      entityId: 'cache-doc',
      payload: {
        'petId': 'pet1',
        'mimeType': 'jpeg',
        'sizeBytes': 4,
        'kind': 'petDocument',
      },
      writtenAt: DateTime.utc(2026, 12, 22),
    );
    final stored = await (db.select(db.localDocumentRows)
          ..where((t) => t.id.equals('cache-doc')))
        .getSingle();
    expect(stored.path, isEmpty);
    await db.close();
  });
}
