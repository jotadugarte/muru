import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// First successful store of an object key wins.
void main() {
  test('[REQ-DOC-005] second put of the same key keeps the first bytes', () async {
    final store = MemoryObjectStore();
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h1'),
      documentId: DocumentId('d1'),
    );
    await store.put(key, const [1, 1, 1]);
    await store.put(key, const [2, 2, 2]);
    expect(await store.get(key), const [1, 1, 1]);
  });
}
