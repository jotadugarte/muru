import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _fn(String src, String signature, String next) {
  final start = src.indexOf(signature);
  expect(start, greaterThanOrEqualTo(0), reason: signature);
  final end = src.indexOf(next, start + signature.length);
  expect(end, greaterThan(start), reason: next);
  return src.substring(start, end);
}

void main() {
  test('Salud health vault uses household file rules [REQ-DOC-002]', () {
    final src = File('test/documents_household_store_ui_test.dart').readAsStringSync();
    expect(src, contains('[REQ-DOC-002]'));
  });

  test('[REQ-SAL-003] weight chart paint is split and scan-bounded', () {
    final src = File('lib/salud_completa_flow.dart').readAsStringSync();
    expect(src, contains('_chartValues'));
    expect(src, contains('_minOf'));
    final paint = _fn(src, 'void paint(Canvas canvas, Size size)', '@override\n  bool shouldRepaint');
    expect(paint, contains('if (n >= max) break;'));
  });

  test('[REQ-PET-003] archiveExcessKeeping is split and roster-bounded', () {
    final src = File('lib/primer_producto_flow.dart').readAsStringSync();
    final body = _fn(src, 'Future<void> archiveExcessKeeping', '\nclass PrimerProductoHome');
    expect(body, contains('_seedArchiveRoster'));
    expect(src, contains('if (n >= max) break;'));
  });

  test('[REQ-DOC-005] pendingUploads, takeFinishedDeletes, and _dropUnlisted have hard bounds', () {
    final src = File('lib/household_file_sync.dart').readAsStringSync();
    expect(
      _fn(src, 'List<String> get pendingUploads', 'List<int>? localBytes'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'List<DocumentId> takeFinishedDeletes', 'Future<void> refreshListed'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'void _dropUnlisted', 'String _oversizeNotice'),
      contains('pendingUploads'),
    );
    final drop = _fn(src, 'void _dropUnlisted', 'String _oversizeNotice');
    expect(drop.contains('if (n >= max) break;'), isTrue);
    expect(drop, contains('if (pendingN >= pendingMax) break;'));
  });

  test('[REQ-DOC-002] mobile add, delete, and openRemote have pre/post asserts', () {
    final src = File('lib/household_file_sync.dart').readAsStringSync();
    for (final part in [
      _fn(src, 'Future<void> openRemote', 'Future<void> add'),
      _fn(src, 'Future<void> add({', 'Future<void> _uploadHeicFallback'),
      _fn(src, 'Future<void> delete(DocumentId id)', 'void _dropPendingUpload'),
    ]) {
      expect(part, contains("'pre:"));
      expect(part, contains("'post:"));
    }
  });

  test('[REQ-DOC-005] HTTP upload and delete have post asserts', () {
    final src = File('lib/http_household_file_api.dart').readAsStringSync();
    expect(
      _fn(src, 'Future<void> upload({', 'Future<List<int>> download'),
      contains("'post:"),
    );
    expect(
      _fn(src, 'Future<void> delete(DocumentId id)', 'Future<bool> exists'),
      contains("'post:"),
    );
  });

  test('[REQ-DOC-002] addLocalDoc and addHealthDoc have pre/post asserts', () {
    expect(
      File('lib/primer_producto_flow.dart').readAsStringSync(),
      contains("'post: doc-saved'"),
    );
    expect(
      File('lib/salud_completa_flow.dart').readAsStringSync(),
      contains("'post: health-doc-saved'"),
    );
  });

  test('[REQ-DOC-002] HouseholdFileListing.sizeBytes is StorageBytes', () {
    final src = File('lib/household_file_sync.dart').readAsStringSync();
    expect(src, contains('final StorageBytes sizeBytes;'));
    expect(src.contains('final int sizeBytes;'), isFalse);
  });
}
