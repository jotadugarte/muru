import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/care_tasks_flow.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_mobile/expenses_flow.dart';
import 'package:muru_mobile/feature_soft_gate_flow.dart';
import 'package:muru_mobile/history_flow.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';
import 'package:muru_mobile/services_flow.dart';
import 'package:muru_sync/muru_sync.dart';

import 'browser_document_store.dart';
import 'web_calendar_bridge.dart';

/// Compile-time API origin from `--dart-define=MURU_API_BASE=...`.
const String kMuruApiBase = String.fromEnvironment('MURU_API_BASE');

/// Wires household web dependencies. REQ-WEB-001
class HouseholdWebBootstrap {
  HouseholdWebBootstrap({
    MuruDatabase? database,
    SyncApi? syncApi,
    String? apiBase,
  }) : db = database ?? MuruDatabase.memory() {
    repo = CimientosRepository(db);
    email = FakeEmailDelivery();
    sms = FakeSmsDelivery();
    invites = InviteService(repo: repo, email: email, sms: sms);
    auth = CaregiverAuthService(repo: repo, email: email);
    final base = (apiBase ?? kMuruApiBase).trim();
    final api = syncApi ??
        (base.isEmpty ? FakeSyncApi() : HttpSyncApi(baseUrl: base));
    sync = SyncClient(repo: repo, api: api);
    docs = BrowserLocalDocumentStore(limit: StorageBytes(5 * 1024 * 1024));
    calendarPush = WebNoExternalPushService();
    final roster = PetRoster(householdId: HouseholdId('h-web'), maxActivePets: 4);
    final actor = ParticipantId('p-web');
    cimientos = CimientosFlowController(
      repo: repo,
      invites: invites,
      sync: sync,
      deepLinks: MagicLinkDeepLinkStub(),
    );
    primer = PrimerProductoController(
      repo: repo,
      calendarPush: calendarPush,
      documentStore: docs,
    );
    salud = SaludCompletaController(
      repo: repo,
      documentStore: docs,
      roster: roster,
      actor: actor,
    );
    incidents = IncidentsController(repo: repo, roster: roster, actor: actor);
    careTasks = CareTasksController(repo: repo, roster: roster, actor: actor);
    history = HistoryController(feed: HouseholdHistoryFeed());
    expenses = ExpensesController(repo: repo, actor: actor);
    services = ServicesController(repo: repo, actor: actor);
    softGate = FeatureSoftGateController(repo: repo, sync: sync);
  }

  final MuruDatabase db;
  late final CimientosRepository repo;
  late final FakeEmailDelivery email;
  late final FakeSmsDelivery sms;
  late final InviteService invites;
  late final CaregiverAuthService auth;
  late final SyncClient sync;
  late final BrowserLocalDocumentStore docs;
  late final WebNoExternalPushService calendarPush;
  late final CimientosFlowController cimientos;
  late final PrimerProductoController primer;
  late final SaludCompletaController salud;
  late final IncidentsController incidents;
  late final CareTasksController careTasks;
  late final HistoryController history;
  late final ExpensesController expenses;
  late final ServicesController services;
  late final FeatureSoftGateController softGate;
}
