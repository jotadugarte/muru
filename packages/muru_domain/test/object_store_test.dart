import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-005 — object store port, no vendor SDK
void main() {
  group('ObjectStorePort [REQ-DOC-005]', () {
    test('[REQ-DOC-005] put get delete; object exists only after successful upload', () async {
      final store = MemoryObjectStore();
      final key = ObjectKey.forDocument(
        householdId: HouseholdId('h1'),
        documentId: DocumentId('d1'),
      );
      expect(await store.get(key), isNull);
      await store.put(key, const [1, 2, 3]);
      expect(await store.get(key), const [1, 2, 3]);
      await store.delete(key);
      expect(await store.get(key), isNull);
    });

    test('[REQ-DOC-008] household isolation: other household key cannot read bytes', () async {
      final store = MemoryObjectStore();
      final a = ObjectKey.forDocument(
        householdId: HouseholdId('h-a'),
        documentId: DocumentId('d1'),
      );
      final b = ObjectKey.forDocument(
        householdId: HouseholdId('h-b'),
        documentId: DocumentId('d1'),
      );
      await store.put(a, const [9, 9, 9]);
      expect(await store.get(b), isNull);
      expect(await store.get(a), const [9, 9, 9]);
    });

    test('[REQ-DOC-005] no public URL', () {
      final store = MemoryObjectStore();
      expect(store.hasPublicUrl, isFalse);
    });
  });
}
