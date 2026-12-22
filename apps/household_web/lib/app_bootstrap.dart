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

/// Wires household web dependencies. REQ-WEB-001 / REQ-AUTH-001
class HouseholdWebBootstrap {
  HouseholdWebBootstrap({
    MuruDatabase? database,
    SyncApi? syncApi,
    String? apiBase,
    AuthSession? session,
    HouseholdId? householdId,
    ParticipantId? participantId,
  })  : db = database ?? MuruDatabase.memory(),
        session = session {
    repo = CimientosRepository(db);
    email = FakeEmailDelivery();
    sms = FakeSmsDelivery();
    invites = InviteService(repo: repo, email: email, sms: sms);
    auth = CaregiverAuthService(repo: repo, email: email);
    final base = (apiBase ?? kMuruApiBase).trim();
    final token = session?.token;
    final api = syncApi ??
        (base.isEmpty
            ? FakeSyncApi()
            : HttpSyncApi(baseUrl: base, authToken: token));
    sync = SyncClient(repo: repo, api: api);
    docs = BrowserLocalDocumentStore(limit: StorageBytes(5 * 1024 * 1024));
    calendarPush = WebNoExternalPushService();

    final hid = householdId ?? HouseholdId('h-web');
    final actor = participantId ?? ParticipantId('p-web');
    final owner = session?.userId ?? UserId('u-owner');
    final ownerEmail = session?.email ?? EmailAddress('owner@muru.app');
    final roster = PetRoster(householdId: hid, maxActivePets: 4);

    cimientos = CimientosFlowController(
      repo: repo,
      invites: invites,
      sync: sync,
      deepLinks: MagicLinkDeepLinkStub(),
      householdId: hid,
      ownerUserId: owner,
      ownerParticipantId: actor,
      ownerEmail: ownerEmail,
      apiBase: base,
      authToken: token,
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

  /// After auth: ensure household for the session user, bind IDs + bearer. REQ-AUTH-001
  static Future<HouseholdWebBootstrap> forSession({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
  }) async {
    final participantId = ParticipantId('p-${session.userId.value}');
    final membership = await prior.repo.householdForUser(session.userId);
    // Prefer API householdId so invitees join the owner's household, not an orphan.
    final HouseholdId householdId;
    if (session.householdId != null) {
      householdId = session.householdId!;
      if (membership == null) {
        final hash = (await prior.repo.getUser(session.userId))?.passwordHash;
        if (hash == null) {
          throw StateError(
            'authenticated user is missing passwordHash — register/login first',
          );
        }
        final isOwner = session.isOwner ?? true;
        if (isOwner) {
          final existingHh = await prior.repo.getHousehold(householdId);
          if (existingHh == null) {
            await prior.repo.createHouseholdWithOwner(
              userId: session.userId,
              email: session.email,
              householdId: householdId,
              participantId: participantId,
              passwordHash: hash,
            );
          } else if (existingHh.ownerUserId != session.userId) {
            await prior.repo.addMember(
              participantId: participantId,
              householdId: householdId,
              userId: session.userId,
              email: session.email,
              role: MemberRole.member,
            );
          } else {
            await prior.repo.addMember(
              participantId: participantId,
              householdId: householdId,
              userId: session.userId,
              email: session.email,
              role: MemberRole.owner,
            );
          }
        } else {
          final ownerId = session.ownerUserId;
          if (ownerId == null) {
            throw StateError(
              'member session missing ownerUserId — cannot join household',
            );
          }
          await prior.repo.ensureHouseholdShell(
            householdId: householdId,
            ownerUserId: ownerId,
          );
          await prior.repo.addMember(
            participantId: participantId,
            householdId: householdId,
            userId: session.userId,
            email: session.email,
            role: MemberRole.member,
          );
        }
      }
    } else if (membership != null) {
      householdId = membership;
    } else {
      householdId = HouseholdId('h-${session.userId.value}');
      final hash = (await prior.repo.getUser(session.userId))?.passwordHash;
      if (hash == null) {
        throw StateError(
          'authenticated user is missing passwordHash — register/login first',
        );
      }
      await prior.repo.createHouseholdWithOwner(
        userId: session.userId,
        email: session.email,
        householdId: householdId,
        participantId: participantId,
        passwordHash: hash,
      );
    }

    return HouseholdWebBootstrap(
      database: prior.db,
      apiBase: kMuruApiBase,
      session: session,
      householdId: householdId,
      participantId: participantId,
    );
  }

  final MuruDatabase db;
  final AuthSession? session;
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
