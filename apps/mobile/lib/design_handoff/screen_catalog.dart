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
      ..._mobile('cimientos', 'Cimientos: hogar, invitaciones y sync base.',
          errorNa: false),
      ..._mobile('primer', 'Primer producto: perfil, comida, calendario, docs.',
          errorNa: false),
      ..._mobile('salud', 'Salud completa: peso, notas, labs, planes, vault.',
          errorNa: false),
      ..._mobile('incidents', 'Incidencias rápidas vinculadas a la mascota.',
          errorNa: false),
      ..._mobile('care_tasks', 'Tareas de cuidado por mascota con atribución.',
          errorNa: false),
      ..._mobile('history', 'Historial del hogar (día a día + filtro clínico).',
          errorNa: true),
      ..._mobile('expenses', 'Gastos compartidos sin doble conteo.',
          errorNa: false),
      ..._mobile('services', 'Contactos y citas externas (sin booking in-app).',
          errorNa: false),
      ..._mobile('soft_gate', 'Soft-gate de features de plan (ai / plus).',
          errorNa: false),
    ];
  }

  static List<ScreenCatalogEntry> _promptAndStubExtras() {
    return const [
      ScreenCatalogEntry(
        id: 'mobile|incidents|prompt|es',
        surface: HandoffSurface.mobile,
        module: 'incidents',
        state: HandoffStateKind.prompt,
        locale: 'es',
        descriptionEs:
            'Prompt de feeding did-not-eat: anotar también como incidencia.',
      ),
      ScreenCatalogEntry(
        id: 'mobile|services|stub|es',
        surface: HandoffSurface.mobile,
        module: 'services',
        state: HandoffStateKind.stub,
        locale: 'es',
        descriptionEs:
            'Stub sin marketplace: intento de reserva in-app rechazado.',
      ),
    ];
  }

  static List<ScreenCatalogEntry> _adminRows() {
    return const [
      ScreenCatalogEntry(
        id: 'admin|admin_login|happy|en',
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.happy,
        locale: 'en',
        descriptionEs: 'Admin login listo (ops, inglés).',
        enSubset: true,
      ),
      ScreenCatalogEntry(
        id: 'admin|admin_login|empty|en',
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.empty,
        locale: 'en',
        descriptionEs: 'Admin logout / formulario de login vacío.',
        enSubset: true,
      ),
      ScreenCatalogEntry(
        id: 'admin|admin_login|error|en',
        surface: HandoffSurface.admin,
        module: 'admin_login',
        state: HandoffStateKind.error,
        locale: 'en',
        descriptionEs: 'Admin login fallido.',
        enSubset: true,
      ),
      ScreenCatalogEntry(
        id: 'admin|catalog|happy|en',
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.happy,
        locale: 'en',
        descriptionEs: 'Editor de catálogo de planes autenticado.',
      ),
      ScreenCatalogEntry(
        id: 'admin|catalog|empty|en',
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.empty,
        locale: 'en',
        descriptionEs: 'Catálogo vacío tras login (si aplica).',
        na: true,
      ),
      ScreenCatalogEntry(
        id: 'admin|catalog|error|en',
        surface: HandoffSurface.admin,
        module: 'catalog',
        state: HandoffStateKind.error,
        locale: 'en',
        descriptionEs: 'Fallo al guardar tier del catálogo.',
      ),
    ];
  }

  static List<ScreenCatalogEntry> _mobile(
    String module,
    String baseDescription, {
    required bool errorNa,
  }) {
    final en = enSubsetModules.contains(module);
    return [
      ..._mobileEs(module, baseDescription, errorNa: errorNa, enSubset: en),
      if (en) ..._mobileEn(module, baseDescription, errorNa: errorNa),
    ];
  }

  static List<ScreenCatalogEntry> _mobileEs(
    String module,
    String baseDescription, {
    required bool errorNa,
    required bool enSubset,
  }) {
    return [
      ScreenCatalogEntry(
        id: 'mobile|$module|happy|es',
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.happy,
        locale: 'es',
        descriptionEs: '$baseDescription Estado feliz con datos.',
        enSubset: enSubset,
      ),
      ScreenCatalogEntry(
        id: 'mobile|$module|empty|es',
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.empty,
        locale: 'es',
        descriptionEs: '$baseDescription Estado vacío.',
        enSubset: enSubset,
      ),
      ScreenCatalogEntry(
        id: 'mobile|$module|error|es',
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.error,
        locale: 'es',
        descriptionEs: '$baseDescription Estado de error.',
        na: errorNa,
        enSubset: enSubset,
      ),
    ];
  }

  static List<ScreenCatalogEntry> _mobileEn(
    String module,
    String baseDescription, {
    required bool errorNa,
  }) {
    return [
      ScreenCatalogEntry(
        id: 'mobile|$module|happy|en',
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.happy,
        locale: 'en',
        descriptionEs: '$baseDescription (captura en). Estado feliz.',
        enSubset: true,
      ),
      ScreenCatalogEntry(
        id: 'mobile|$module|empty|en',
        surface: HandoffSurface.mobile,
        module: module,
        state: HandoffStateKind.empty,
        locale: 'en',
        descriptionEs: '$baseDescription (captura en). Estado vacío.',
        enSubset: true,
      ),
      if (!errorNa)
        ScreenCatalogEntry(
          id: 'mobile|$module|error|en',
          surface: HandoffSurface.mobile,
          module: module,
          state: HandoffStateKind.error,
          locale: 'en',
          descriptionEs: '$baseDescription (captura en). Estado de error.',
          enSubset: true,
        ),
    ];
  }
}
