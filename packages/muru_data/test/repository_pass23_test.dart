import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-SAL-005] pulling an older lab row does not restore a deleted attachment',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    final at = DateTime.utc(2026, 12, 3);
    await repo.saveLabResult(
      LabResult(
        id: LabResultId('lab-miss'),
        petId: PetId('pet1'),
        title: 'CBC',
        recordedAt: at,
        analytes: [
          LabAnalyte(name: 'WBC', valueText: '9', unitText: 'k'),
        ],
        attachmentId: DocumentId('pdf1'),
      ),
      writtenAt: at,
    );
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('pdf1'),
        petId: PetId('pet1'),
        mimeType: MimeType.pdf,
        path: FilePath('/pdf1.pdf'),
        size: StorageBytes(4),
        kind: LocalDocKind.health,
      ),
      writtenAt: at,
    );
    await repo.deleteLocalDocumentMeta(DocumentId('pdf1'));
    await repo.upsertSyncEntity(
      entityType: 'lab_result',
      entityId: 'lab-miss',
      payload: {
        'petId': 'pet1',
        'title': 'CBC',
        'recordedAt': at.toIso8601String(),
        'analytes': [
          {'name': 'WBC', 'valueText': '9', 'unitText': 'k'},
        ],
        'attachmentId': 'pdf1',
        'attachmentMissing': false,
      },
      writtenAt: at,
    );
    final lab = (await repo.labResultsFor(PetId('pet1')))
        .singleWhere((row) => row.id.value == 'lab-miss');
    expect(lab.attachmentMissing, isTrue);
    expect(lab.attachmentId, isNull);
  });
}
