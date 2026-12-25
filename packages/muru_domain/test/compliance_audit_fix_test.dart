import 'dart:io';

import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-DOC-005] MemoryObjectStore.delete has pre/post asserts', () {
    final src = File('lib/src/household_file_crypto.dart').readAsStringSync();
    final store = src.indexOf('class MemoryObjectStore');
    expect(store, greaterThan(0));
    final start = src.indexOf('Future<void> delete(ObjectKey key)', store);
    expect(start, greaterThan(store));
    final body = src.substring(start, src.indexOf('}', start) + 1);
    expect(body, contains("'pre:"));
    expect(body, contains("'post:"));
  });

  test('[REQ-DOC-005] MemoryObjectStore.delete removes the object', () async {
    final store = MemoryObjectStore();
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h1'),
      documentId: DocumentId('d1'),
    );
    await store.put(key, const [1, 2, 3]);
    await store.delete(key);
    expect(await store.get(key), isNull);
  });
}
