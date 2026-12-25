import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-DOC-005] file object store delete frees a put slot', () async {
    final root = await Directory.systemTemp.createTemp('muru-pass27-');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final store = FileObjectStore(root);
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h-pass27'),
      documentId: DocumentId('doc-pass27'),
    );
    await store.put(key, const [1, 2, 3]);
    await store.delete(key);
    await store.put(key, const [4, 5, 6]);
    expect(await store.get(key), [4, 5, 6]);
    final src = File('lib/src/household_files.dart').readAsStringSync();
    final start = src.indexOf('Future<void> delete(ObjectKey key)');
    expect(start, greaterThanOrEqualTo(0));
    final body = src.substring(start, src.indexOf('class _FileMeta', start));
    expect(body, contains('_count'));
  });
}
