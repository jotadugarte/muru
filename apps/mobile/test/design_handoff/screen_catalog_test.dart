// [BM-060] ScreenCatalog locked inventory
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// ScreenCatalog fixture matrix — Pending #6 / DH-FC-3 / DH-FC-4 / DH-FC-6
void main() {
  test('catalog covers Done mobile modules + admin + extras', () {
    final all = ScreenCatalog.all();
    final modules = all.map((e) => e.module).toSet();
    expect(
      modules,
      containsAll([
        'cimientos',
        'primer',
        'salud',
        'incidents',
        'care_tasks',
        'history',
        'expenses',
        'services',
        'soft_gate',
        'admin_login',
        'catalog',
      ]),
    );
    expect(
      all.any((e) => e.state == HandoffStateKind.prompt && e.module == 'incidents'),
      isTrue,
    );
    expect(
      all.any((e) => e.state == HandoffStateKind.stub && e.module == 'services'),
      isTrue,
    );
  });

  test('history error is n/a; capturable excludes n/a', () {
    final historyError = ScreenCatalog.all().singleWhere(
      (e) =>
          e.module == 'history' &&
          e.state == HandoffStateKind.error &&
          e.locale == 'es',
    );
    expect(historyError.na, isTrue);
    expect(
      ScreenCatalog.capturable().any((e) => e.id == historyError.id),
      isFalse,
    );
  });

  test('en subset modules match DH-FC-4 lock', () {
    expect(
      ScreenCatalog.enSubsetModules,
      {
        'primer',
        'salud',
        'incidents',
        'care_tasks',
        'soft_gate',
        'admin_login',
      },
    );
    final en = ScreenCatalog.capturable().where((e) => e.locale == 'en');
    for (final row in en) {
      if (row.surface == HandoffSurface.admin && row.module == 'catalog') {
        continue; // admin catalog PNGs are English ops UI, not caregiver en-subset
      }
      expect(ScreenCatalog.enSubsetModules.contains(row.module), isTrue);
    }
  });

  test('every capturable entry has Spanish description', () {
    for (final e in ScreenCatalog.capturable()) {
      expect(e.descriptionEs.trim(), isNotEmpty);
      expect(e.descriptionEs.length, greaterThan(80));
      expect(e.pngFileName.endsWith('.png'), isTrue);
    }
  });

  test('error descriptions say what failed and what user can do', () {
    final errors = ScreenCatalog.capturable()
        .where((e) => e.state == HandoffStateKind.error);
    for (final e in errors) {
      final d = e.descriptionEs.toLowerCase();
      expect(d.contains('error'), isTrue, reason: e.id);
      expect(
        d.contains('reintent') ||
            d.contains('retry') ||
            d.contains('cerrar') ||
            d.contains('dismiss'),
        isTrue,
        reason: e.id,
      );
    }
  });
}
