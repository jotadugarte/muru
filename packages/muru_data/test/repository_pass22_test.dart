import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-DOC-001] a /photos/ device path is persisted as empty and read as cache',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('o@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId('photo-1'),
        petId: PetId('pet1'),
        mimeType: MimeType.jpeg,
        path: FilePath('/photos/photo-1.jpg'),
        size: StorageBytes(4),
        kind: LocalDocKind.profilePhoto,
      ),
      writtenAt: DateTime.utc(2026, 12, 22),
    );
    final docs = await repo.documentsFor(PetId('pet1'));
    expect(docs.single.path.value.startsWith('/photos/'), isFalse);
  });
}
