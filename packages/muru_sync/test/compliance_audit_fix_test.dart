import 'dart:io';

import 'package:test/test.dart';

String _fn(String src, String signature, String next) {
  final start = src.indexOf(signature);
  expect(start, greaterThanOrEqualTo(0), reason: signature);
  final end = src.indexOf(next, start + signature.length);
  expect(end, greaterThan(start), reason: next);
  return src.substring(start, end);
}

void main() {
  late String src;

  setUpAll(() {
    src = File('lib/src/sync_client.dart').readAsStringSync();
  });

  test('[REQ-SYNC-001] primer and salud pet push loops have hard release bounds', () {
    expect(
      _fn(src, 'Future<void> pushPrimerProducto', 'Future<void> pushSaludCompleta'),
      contains('if (p >= maxPets) break;'),
    );
    expect(
      _fn(src, 'Future<void> pushSaludCompleta', 'Future<void> pushDocumentMetaDeletes'),
      contains('if (p >= maxPets) break;'),
    );
  });

  test('[REQ-SAL-005] salud and lab push row loops have hard release bounds', () {
    expect(
      _fn(src, 'Future<List<Map<String, Object?>>> _medicationPushRows',
          'Future<List<Map<String, Object?>>> _vaccinePushRows'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<Map<String, Object?>>> _vaccinePushRows',
          'Future<List<Map<String, Object?>>> _documentMetaPushRows'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<Map<String, Object?>>> _documentMetaPushRows',
          'Future<List<Map<String, Object?>>> _saludCompletaPushRows'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<Map<String, Object?>>> _labResultPushRows',
          'Future<List<Map<String, Object?>>> _treatmentPlanPushRows'),
      contains('if (n >= max) break;'),
    );
  });
}
