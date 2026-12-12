import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_sync/muru_sync.dart';

/// Primer producto entry (profile, feeding, calendar, Salud, local docs).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = MuruDatabase.memory();
  final repo = CimientosRepository(db);
  final sync = SyncClient(repo: repo, api: FakeSyncApi());
  // FC-C1: doc limit comes from cached plan catalog, not a UI hard-code.
  await sync.syncPlanCatalog();
  final docBytes = await repo.localDocumentByteLimit();
  final controller = PrimerProductoController(
    repo: repo,
    calendarPush: ExternalCalendarPushService(
      google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
      apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
    ),
    documentStore: LocalDocumentStore(limit: StorageBytes(docBytes)),
  );
  runApp(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: PrimerProductoHome(controller: controller),
  ));
}
