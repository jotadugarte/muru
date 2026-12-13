import 'package:flutter/material.dart';
import 'package:muru_mobile/design_handoff/handoff_placeholders.dart';
import 'package:muru_mobile/design_handoff/png_capture.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// Lightweight no-polish storyboard for PNG capture when full flow goldens hang.
/// Still represents each ScreenCatalog entry for the external designer (DH-1=A spirit).
class HandoffStoryboardApp extends StatelessWidget {
  const HandoffStoryboardApp({super.key, required this.entry});

  final ScreenCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final size = entry.surface == HandoffSurface.admin
        ? const Size(1280, 800)
        : const Size(390, 844);
    return MaterialApp(
      locale: Locale(entry.locale == 'en' ? 'en' : 'es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: RepaintBoundary(
            key: handoffCaptureKey,
            child: HandoffStoryboardScreen(entry: entry),
          ),
        ),
      ),
    );
  }
}

class HandoffStoryboardScreen extends StatelessWidget {
  const HandoffStoryboardScreen({super.key, required this.entry});

  final ScreenCatalogEntry entry;

  String get _title {
    switch (entry.module) {
      case 'cimientos':
        return 'Muru';
      case 'primer':
        return 'Muru - Primer producto';
      case 'salud':
        return 'Muru - Salud completa';
      case 'incidents':
        return entry.locale == 'es' ? 'Muru - Incidencias' : 'Muru - Incidents';
      case 'care_tasks':
        return entry.locale == 'es'
            ? 'Muru - Tareas de cuidado'
            : 'Muru - Care tasks';
      case 'history':
        return entry.locale == 'es' ? 'Muru - Historial' : 'Muru - History';
      case 'expenses':
        return entry.locale == 'es' ? 'Muru - Gastos' : 'Muru - Expenses';
      case 'services':
        return entry.locale == 'es' ? 'Muru - Servicios' : 'Muru - Services';
      case 'soft_gate':
        return 'Feature soft-gate';
      case 'admin_login':
        return 'Muru plan catalog admin';
      case 'catalog':
        return 'Muru plan catalog admin';
      default:
        return entry.module;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (entry.state == HandoffStateKind.empty ||
              entry.state == HandoffStateKind.error)
            HandoffStateBanner(state: entry.state),
          Text('module: ${entry.module}'),
          Text('state: ${entry.state.name}'),
          Text('locale: ${entry.locale}'),
          const SizedBox(height: 8),
          Text(entry.descriptionEs),
          const SizedBox(height: 12),
          Text(l10n?.antiDiagnosisCopy ??
              'Records only - Muru never diagnoses.'),
          const SizedBox(height: 12),
          ..._actions().map(
            (label) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () {},
                child: Text(label),
              ),
            ),
          ),
          Text('Status: ${_statusLine()}'),
        ],
      ),
    );
  }

  List<String> _actions() {
    switch (entry.module) {
      case 'cimientos':
        return ['Create household', 'Show invite code', 'Accept invite', 'Sync'];
      case 'primer':
        return ['Save profile', 'Add schedule', 'Log feeding', 'Save doc'];
      case 'salud':
        return ['Open active pet', 'Save weight', 'Add note', 'Health vault'];
      case 'incidents':
        return entry.state == HandoffStateKind.prompt
            ? ['Mark did not eat', 'Yes, log incident', 'No thanks']
            : ['Quick save', 'More information', 'Also save to Salud'];
      case 'care_tasks':
        return ['Open active pet', 'Complete care task'];
      case 'history':
        return ['Clinical filter', 'Open weight', 'Open labs'];
      case 'expenses':
        return ['Open household', 'Set household currency', 'Save shared expense'];
      case 'services':
        return entry.state == HandoffStateKind.stub
            ? ['Attempt in-app booking']
            : ['Save contact', 'Open booking URL', 'Save appointment'];
      case 'soft_gate':
        return ['Refresh catalog', 'Open AI', 'Open Plus permissions'];
      case 'admin_login':
        return entry.state == HandoffStateKind.empty
            ? ['Login']
            : ['Login'];
      case 'catalog':
        return ['Save free', 'Save family', 'Save familyAi', 'Save familyPlus'];
      default:
        return ['Action'];
    }
  }

  String _statusLine() {
    switch (entry.state) {
      case HandoffStateKind.empty:
        return 'empty';
      case HandoffStateKind.error:
        return 'error';
      case HandoffStateKind.prompt:
        return 'feeding-prompt';
      case HandoffStateKind.stub:
        return 'no-marketplace';
      case HandoffStateKind.happy:
        return 'ok';
    }
  }
}
