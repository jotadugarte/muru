import 'dart:io';

import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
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
    src = File('lib/src/repository.dart').readAsStringSync();
  });

  test('[REQ-DOC-005] document collection loops have hard release bounds', () {
    expect(
      _fn(src, 'Future<List<({LocalDocument doc, DateTime writtenAt})>> documentsWithWrittenAt',
          'Future<List<({CalendarEvent event, DateTime writtenAt})>>'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<DocumentMetaDelete>> documentMetaDeletes',
          'Future<void> applyDocumentMetaDelete'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<LocalDocument>> documentsFor',
          'Future<List<PetRecord>> petsFor'),
      contains('if (n >= max) break;'),
    );
  });

  test('[REQ-SAL-005] saveLabResult analyte loop and catalog loops have hard release bounds', () {
    expect(
      _fn(src, 'Future<void> saveLabResult', 'Future<List<LabResult>> labResultsFor'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<void> cachePlanCatalog', 'Future<List<CachedPlanTier>> cachedPlanCatalog'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'Future<List<CachedPlanTier>> cachedPlanCatalog', 'Map<String, bool> _decodeFeatures'),
      contains('if (n >= max) break;'),
    );
  });

  test('[REQ-DOC-005] document and catalog mutations have pre/post asserts', () {
    final saveMeta = _fn(src, 'Future<void> saveLocalDocumentMeta',
        'Future<void> deleteLocalDocumentMeta');
    expect(saveMeta, contains("assert("));
    expect(saveMeta, contains("'pre:"));
    expect(saveMeta, contains("'post:"));
    expect(
      _fn(src, 'Future<void> applyDocumentMetaDelete', 'Future<bool> _documentTombstoned'),
      contains("'post:"),
    );
    final lab = _fn(src, 'Future<void> saveLabResult', 'Future<List<LabResult>> labResultsFor');
    expect(lab, contains("'pre:"));
    expect(lab, contains("'post:"));
    final cache = _fn(src, 'Future<void> cachePlanCatalog',
        'Future<List<CachedPlanTier>> cachedPlanCatalog');
    expect(cache, contains("'post:"));
    expect(cache, contains('tiers.length >'));
  });

  test('[REQ-PLAN-002] cachePlanCatalog keeps a four-tier catalog', () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    await repo.cachePlanCatalog([
      for (final tier in PlanTier.values)
        CachedPlanTier(tier: tier, maxSeats: 2),
    ]);
    expect((await repo.cachedPlanCatalog()).length, 4);
  });
}
