import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/household_zip_export.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/http_household_session.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/production_heic_converter.dart';
import 'package:muru_sync/muru_sync.dart';

const String kMuruApiBase = String.fromEnvironment('MURU_API_BASE');
const String kMuruApiToken = String.fromEnvironment('MURU_API_TOKEN');
const String kMuruHouseholdId = String.fromEnvironment('MURU_HOUSEHOLD_ID');

/// App entry: Primer producto + Documents/Settings backup-export (Pending #7).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final wired = await _bootstrapMuru();
  runApp(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MuruRootHome(primer: wired.primer, backup: wired.backup),
    ),
  );
}

Future<({PrimerProductoController primer, DocumentBackupExportController backup})>
    _bootstrapMuru() async {
  final db = MuruDatabase.memory();
  final repo = CimientosRepository(db);
  const apiBase = kMuruApiBase;
  final syncApi = apiBase.trim().isEmpty
      ? FakeSyncApi()
      : HttpSyncApi(baseUrl: apiBase, authToken: kMuruApiToken);
  final sync = SyncClient(repo: repo, api: syncApi);
  // FC-C1: doc limit comes from cached plan catalog, not a UI hard-code.
  await sync.syncPlanCatalog();
  final hold = await _bootSessionHold(repo, apiBase);
  final docBytes = await repo.localDocumentByteLimit();
  final documentStore = LocalDocumentStore(limit: StorageBytes(docBytes));
  final fileClient = await _wireHouseholdFiles(
    sync: sync,
    documentStore: documentStore,
    docBytes: docBytes,
    apiBase: apiBase,
    sessionHousehold: hold.id,
    startOffline: hold.offline,
  );
  Future<void> applyCatalogLimits() =>
      _applyCatalogLimits(repo, documentStore, fileClient);
  await applyCatalogLimits();
  Future<void> confirmWrite() =>
      _confirmSessionWrite(sync, repo, apiBase, fileClient, hold);
  final householdFiles = MobileHouseholdScreenFiles(
    fileClient,
    beforeWrite: confirmWrite,
    applyCatalogCap: applyCatalogLimits,
  );
  final primer = PrimerProductoController(
    repo: repo,
    calendarPush: ExternalCalendarPushService(
      google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
      apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
    ),
    documentStore: documentStore,
    householdFiles: householdFiles,
  );
  householdFiles.afterRefresh = primer.completePendingPhotoReplace;
  final actor = ParticipantId('p-pp');
  final backup = DocumentBackupExportController(
    documentStore: documentStore,
    actor: actor,
    householdParticipants: [actor],
    petIds: const [],
    fileExists: (_) => false,
    bytesForPath: (_) => const [],
    share: (bytes, name) async => ShareOutcome.shared,
    householdZip: HouseholdMobileZipExporter(
      files: fileClient,
      beforeWrite: confirmWrite,
    ),
    householdFiles: householdFiles,
    repo: repo,
  );
  return (primer: primer, backup: backup);
}

Future<HouseholdId?> _resolveSessionHousehold(
  CimientosRepository repo,
  String apiBase,
) async {
  final fromEnv = kMuruHouseholdId.trim();
  if (apiBase.trim().isEmpty || kMuruApiToken.trim().isEmpty) {
    return fromEnv.isEmpty ? null : HouseholdId(fromEnv);
  }
  try {
    final session = await fetchHouseholdSession(
      baseUrl: apiBase,
      token: kMuruApiToken,
    );
    if (session != null) {
      repo.assignHouseholdPlan(session.planTier);
      return session.householdId;
    }
  } catch (error) {
    // Unreachable API is offline, not a missing session. REQ-DOC-005
    if (householdSessionUnreachable(error)) rethrow;
  }
  return null;
}

Future<void> _pushSessionPets(SyncClient sync, HouseholdId? sessionHousehold) async {
  if (sessionHousehold == null) {
    if (kMuruApiToken.trim().isNotEmpty) {
      throw StateError('session lookup failed');
    }
    final smokeHousehold = HouseholdId('h-pp');
    await sync.pushPrimerProducto(smokeHousehold);
    return;
  }
  await sync.pushLocalPetsToRemote(
    localHouseholdIds: [
      HouseholdId('h-pp'),
      HouseholdId('h-sc'),
      HouseholdId('h-inc'),
    ],
    remoteHouseholdId: sessionHousehold,
  );
  await sync.pushDocumentMetaDeletes(sessionHousehold);
}

Future<HouseholdFileMobileClient> _wireHouseholdFiles({
  required SyncClient sync,
  required LocalDocumentStore documentStore,
  required int docBytes,
  required String apiBase,
  required HouseholdId? sessionHousehold,
  bool startOffline = false,
}) async {
  final fileApi = apiBase.trim().isEmpty
      ? FakeHouseholdFileApi()
      : HttpHouseholdFileApi(baseUrl: apiBase, authToken: kMuruApiToken);
  final fileClient = HouseholdFileMobileClient(
    api: fileApi,
    store: documentStore,
    upload: HouseholdDocumentUpload(
      maxFileSizeBytes: StorageBytes(docBytes),
      heicConverter: ProductionHeicConverter(),
    ),
  );
  if (startOffline) fileClient.online = false;
  var flushWrites = true;
  try {
    await _pushSessionPets(sync, sessionHousehold);
    await fileClient.refreshListed();
  } catch (_) {
    flushWrites = false;
  }
  if (flushWrites) {
    try {
      await fileClient.flushPending();
      await fileClient.uploadLeftovers();
    } catch (_) {}
  }
  return fileClient;
}

class _SessionHold {
  HouseholdId? id;
  bool offline = false;
}

Future<_SessionHold> _bootSessionHold(
  CimientosRepository repo,
  String apiBase,
) async {
  final hold = _SessionHold();
  try {
    hold.id = await _resolveSessionHousehold(repo, apiBase);
  } catch (_) {
    hold.offline = true;
  }
  return hold;
}

Future<void> _applyCatalogLimits(
  CimientosRepository repo,
  LocalDocumentStore documentStore,
  HouseholdFileMobileClient fileClient,
) async {
  final bytes = await repo.localDocumentByteLimit();
  documentStore.applyLimit(StorageBytes(bytes));
  fileClient.upload.applyMaxFileSizeBytes(StorageBytes(bytes));
}

Future<void> _confirmSessionWrite(
  SyncClient sync,
  CimientosRepository repo,
  String apiBase,
  HouseholdFileMobileClient files,
  _SessionHold hold,
) async {
  try {
    hold.id = await _resolveSessionHousehold(repo, apiBase);
    files.online = true;
    hold.offline = false;
  } catch (error) {
    hold.offline = true;
    files.online = false;
    rethrow;
  }
  try {
    await _pushSessionPets(sync, hold.id);
  } catch (error) {
    if (householdSessionUnreachable(error)) files.online = false;
    rethrow;
  }
}

/// Thin shell so María can open Primer, Documents, and Settings (BE-12=C).
class MuruRootHome extends StatelessWidget {
  const MuruRootHome({super.key, required this.primer, required this.backup});

  final PrimerProductoController primer;
  final DocumentBackupExportController backup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n?.appTitleRoot ?? 'Müru')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PrimerProductoHome(controller: primer),
                ),
              );
            },
            child: Text(l10n?.appTitlePrimerProducto ?? 'Primer producto'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DocumentsBackupHome(controller: backup),
                ),
              );
            },
            child: Text(l10n?.appTitleDocumentsBackup ?? 'Documents'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsHome(controller: backup),
                ),
              );
            },
            child: Text(l10n?.appTitleSettings ?? 'Settings'),
          ),
        ],
      ),
    );
  }
}
