import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// Pass-7 review: truncated object leftovers are not a finished store.
void main() {
  test('[REQ-DOC-005] truncated object file is not a finished store', () async {
    final dir = await Directory.systemTemp.createTemp('muru-objects-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final objects = FileObjectStore(dir);
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h-trunc'),
      documentId: DocumentId('d-trunc'),
    );
    final file = File('${dir.path}/h-trunc/d-trunc');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(utf8.encode('trunc'));
    await File('${file.path}.putting').create();
    expect(await objects.get(key), isNull);
    await objects.put(key, utf8.encode('full-cipher-bytes'));
    expect(await objects.get(key), utf8.encode('full-cipher-bytes'));
  });
}
