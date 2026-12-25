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
  test('[REQ-PLAN-002] plan catalog and sync push loops have hard release bounds', () {
    final catalog = File('lib/src/plan_catalog_store.dart').readAsStringSync();
    expect(
      _fn(catalog, 'Future<void> ensureDefaultTiers', 'Future<PlanCatalog> readCatalog'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(catalog, 'Future<PlanCatalog> readCatalog', 'Future<PlanTierConfig> updateTier'),
      contains('if (n >= max) break;'),
    );
    final push = _fn(
      File('lib/src/sync_store.dart').readAsStringSync(),
      'Future<PushResult> push',
      'Future<PullResult> pull',
    );
    expect(push, contains('if (n >= max) break;'));
  });

  test('[REQ-PLAN-002] auth persist planTiers loop has a hard release bound', () {
    final persist = _fn(
      File('lib/src/household_auth.dart').readAsStringSync(),
      'Future<void> _persist()',
      'List<Map<String, Object?>> _sessionPayloads',
    );
    expect(persist, contains('_bound('));
    expect(persist.contains('for (final e in _householdPlanTiers.entries)'), isFalse);
  });

  test('[REQ-DOC-005] file store and handlers have pre/post asserts', () {
    final files = File('lib/src/household_files.dart').readAsStringSync();
    expect(
      _fn(files, 'Future<void> put(ObjectKey key, List<int> ciphertext)',
          'Future<void> _putLocked'),
      contains("'post:"),
    );
    expect(
      _fn(files, 'Future<void> delete(ObjectKey key)', 'class _FileMeta'),
      contains("'pre:"),
    );
    expect(
      _fn(files, 'Future<void> delete(ObjectKey key)', 'class _FileMeta'),
      contains("'post:"),
    );
    expect(
      _fn(
        files,
        'Future<({int status, Map<String, Object?> body, List<int>? bytes})> upload({',
        'Future<({int status, Map<String, Object?> body, List<int>? bytes})> _storeNew',
      ),
      contains("'pre:"),
    );
    expect(
      _fn(
        files,
        'Future<({int status, Map<String, Object?> body})> delete({',
        'Future<({int status, Map<String, Object?> body})> list({',
      ),
      contains("'pre:"),
    );
  });

  test('[REQ-DOC-005] meta store mutations have asserts and domain types', () {
    final src = File('lib/src/household_file_meta_store.dart').readAsStringSync();
    expect(src, contains('final StorageBytes sizeBytes;'));
    expect(src, contains('final PetId? petId;'));
    expect(src.contains('final int sizeBytes;'), isFalse);
    expect(src, contains('required UserId userId'));
    expect(
      _fn(src, 'Future<void> recordPaceHit', 'Future<bool> claimPaceHit'),
      contains("'post:"),
    );
    expect(
      _fn(src, 'Future<bool> claimPaceHit', 'Future<void> releasePaceHit'),
      contains("'post:"),
    );
    expect(
      _fn(src, 'Future<void> saveKey', 'Future<HouseholdFileMeta?> readMeta'),
      contains("'post:"),
    );
    expect(
      _fn(src, 'Future<void> saveMeta', 'Future<bool> tryInsertMeta'),
      contains("'pre:"),
    );
    expect(
      _fn(src, 'Future<bool> tryInsertMeta', 'Future<void> deleteMeta'),
      contains("'post:"),
    );
    expect(
      _fn(src, 'Future<void> deleteMeta', 'Future<void> markPutting'),
      contains("'post:"),
    );
  });
}
