import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('[REQ-SYNC-001] meta and sync store APIs take DocumentId and PetId', () {
    final meta = File('lib/src/household_file_meta_store.dart').readAsStringSync();
    final sync = File('lib/src/sync_store.dart').readAsStringSync();
    expect(meta, contains('DocumentId documentId'));
    expect(sync, contains('PetId petId'));
    expect(sync, contains('DocumentId documentId'));
  });
}
