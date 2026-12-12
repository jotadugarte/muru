import 'package:muru_mobile/design_handoff/handoff_descriptions.dart';

/// Design-handoff ScreenCatalog (Pending #6). Capture inventory only — not domain.
/// DH-1=A DH-3=B DH-4=A DH-FC-3=A DH-FC-4=A DH-FC-6 DH-7
enum HandoffSurface { mobile, admin }

enum HandoffStateKind {
  happy,
  empty,
  error,
  prompt,
  stub,
}

class ScreenCatalogEntry {
  const ScreenCatalogEntry({
    required this.id,
    required this.surface,
    required this.module,
    required this.state,
    required this.locale,
    required this.descriptionEs,
    this.na = false,
    this.enSubset = false,
  });

  final String id;
  final HandoffSurface surface;
  final String module;
  final HandoffStateKind state;
  final String locale;
  final String descriptionEs;
  final bool na;
  final bool enSubset;

  String get pngFileName =>
      '${surface.name}|$module|${state.name}|$locale.png';

  bool get shouldCapture => !na;
}

/// Locked catalog for Pending #6 design handoff.
class ScreenCatalog {
  ScreenCatalog._();

  static const enSubsetModules = <String>{
    'primer',
    'salud',
    'incidents',
    'care_tasks',
    'soft_gate',
    'admin_login',
  };

  static List<ScreenCatalogEntry> all() {
    final rows = <ScreenCatalogEntry>[
      ..._caregiverModules(),
      ..._promptAndStubExtras(),
      ..._adminRows(),
    ];
    return List<ScreenCatalogEntry>.unmodifiable(rows);
  }

  static List<ScreenCatalogEntry> capturable() =>
      all().where((e) => e.shouldCapture).toList(growable: false);

  static List<ScreenCatalogEntry> _caregiverModules() {
    return [
      ..._mobile('cimientos', errorNa: false),
      ..._mobile('primer', errorNa: false),
      ..._mobile('salud', errorNa: false),
      ..._mobile('incidents', errorNa: false),
      ..._mobile('care_tasks', errorNa: false),
      ..._mobile('history', errorNa: true),
      ..._mobile('expenses', errorNa: false),
      ..._mobile('services', errorNa: false),
      ..._mobile('soft_gate', errorNa: false),
    ];
  }

  static List<ScreenCatalogEntry> _promptAndStubExtras() {
    return [
      _entry(
        surface: HandoffSurface.mobile,
        module: 'incidents',
        state: HandoffStateKind.prompt,
        locale: 'es',
      ),
      _entry(
        surface: HandoffSurface.mobile,
        module: 'services',
        state: HandoffStateKind.stub,
        locale: 'es',
      ),
    ];
  }

  static List<ScreenCatalogEntry> _adminRows() {
    return [
      _entry(
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.happy,
        locale: 'en',
        enSubset: true,
      ),
      _entry(
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.empty,
        locale: 'en',
        enSubset: true,
      ),
      _entry(
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.error,
        locale: 'en',
        enSubset: true,
      ),
      _entry(
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.happy,
        locale: 'en',
      ),
      _entry(
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.empty,
        locale: 'en',
        na: true,
      ),
      _entry(
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.error,
        locale: 'en',
      ),
    ];
  }

  static List<ScreenCatalogEntry> _mobile(
    String module, {
    required bool errorNa,
  }) {
    final en = enSubsetModules.contains(module);
    return [
      _entry(
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.happy,
        locale: 'es',
        enSubset: en,
      ),
      _entry(
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.empty,
        locale: 'es',
        enSubset: en,
      ),
      _entry(
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.error,
        locale: 'es',
        na: errorNa,
        enSubset: en,
      ),
      if (en) ...[
        _entry(
          surface: HandoffSurface.mobile,
          module: module,
          state: HandoffStateKind.happy,
          locale: 'en',
          enSubset: true,
        ),
        _entry(
          surface: HandoffSurface.mobile,
          module: module,
          state: HandoffStateKind.empty,
          locale: 'en',
          enSubset: true,
        ),
        if (!errorNa)
          _entry(
            surface: HandoffSurface.mobile,
            module: module,
            state: HandoffStateKind.error,
            locale: 'en',
            enSubset: true,
          ),
      ],
    ];
  }

  static ScreenCatalogEntry _entry({
    required HandoffSurface surface,
    required String module,
    required HandoffStateKind state,
    required String locale,
    bool na = false,
    bool enSubset = false,
  }) {
    final draft = ScreenCatalogEntry(
      id: '${surface.name}|$module|${state.name}|$locale',
      surface: surface,
      module: module,
      state: state,
      locale: locale,
      descriptionEs: '',
      na: na,
      enSubset: enSubset,
    );
    return ScreenCatalogEntry(
      id: draft.id,
      surface: surface,
      module: module,
      state: state,
      locale: locale,
      descriptionEs: HandoffDescriptions.forEntry(draft),
      na: na,
      enSubset: enSubset,
    );
  }
}
