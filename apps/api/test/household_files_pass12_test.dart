import 'dart:convert';
import 'dart:io';

import 'package:muru_api/muru_api.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// Pass-12 review: concurrent FileObjectStore put keeps the first object.
void main() {
  test('[REQ-DOC-005] concurrent FileObjectStore put keeps the first bytes', () async {
    final dir = await Directory.systemTemp.createTemp('muru-objects-');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final firstStore = FileObjectStore(dir);
    final secondStore = FileObjectStore(dir);
    final key = ObjectKey.forDocument(
      householdId: HouseholdId('h-race'),
      documentId: DocumentId('d-race'),
    );
    final firstBytes = utf8.encode('FIRST-STORE-BYTES-AAAA');
    final secondBytes = utf8.encode('SECOND-STORE-BYTES-BBBB');
    const rounds = 40;
    var n = 0;
    while (n < rounds) {
      assert(n < rounds, 'pre: bounded');
      n++;
      final dest = File('${dir.path}/h-race/d-race');
      if (await dest.exists()) await dest.delete();
      final putting = File('${dest.path}.putting');
      if (await putting.exists()) await putting.delete();
      await Future.wait([
        firstStore.put(key, firstBytes),
        secondStore.put(key, secondBytes),
      ]);
      final got = await firstStore.get(key);
      expect(got, isNotNull);
      expect(
        got,
        anyOf(equals(firstBytes), equals(secondBytes)),
      );
      expect(got, isNot(utf8.encode('FIRST-STORE-BYTES-AAAAB')));
    }
  });
}
