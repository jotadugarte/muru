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
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/production_heic_converter.dart';
import 'package:muru_sync/muru_sync.dart';

import 'browser_document_store.dart';
import 'household_web_files.dart';
import 'household_web_zip.dart';
import 'web_calendar_bridge.dart';
import 'web_household_screen_files.dart';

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
    HouseholdFileApi? fileApi,
  })  : db = database ?? MuruDatabase.memory(),
        session = session {
    _wireCore(syncApi: syncApi, apiBase: apiBase, fileApi: fileApi);
    _wireFlows(
      householdId: householdId,
      participantId: participantId,
      apiBase: apiBase,
    );
  }

  void _wireCore({
    SyncApi? syncApi,
    String? apiBase,
    HouseholdFileApi? fileApi,
  }) {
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
    final filesApi = fileApi ??
        (base.isEmpty
            ? FakeHouseholdFileApi()
            : HttpHouseholdFileApi(baseUrl: base, authToken: token));
    webFiles = HouseholdWebFileClient(
      api: filesApi,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
      documentStore: docs,
    );
    screenFiles = WebHouseholdScreenFiles(
      webFiles,
      beforeWrite: pushSessionPets,
      applyCatalogCap: applyCatalogCap,
      petArchived: (petId) async =>
          (await repo.getPetProfile(petId))?.archived ?? false,
    );
    zip = HouseholdWebZipExporter(
      files: webFiles,
      api: filesApi,
      beforeWrite: pushSessionPets,
    );
    calendarPush = WebNoExternalPushService();
  }

  void _wireFlows({
    HouseholdId? householdId,
    ParticipantId? participantId,
    String? apiBase,
  }) {
    final hid = householdId ?? HouseholdId('h-web');
    final actor = participantId ?? ParticipantId('p-web');
    final owner = session?.userId ?? UserId('u-owner');
    final ownerEmail = session?.email ?? EmailAddress('owner@muru.app');
    final roster = PetRoster(householdId: hid, maxActivePets: 4);
    final base = (apiBase ?? kMuruApiBase).trim();
    final token = session?.token;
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
      householdFiles: screenFiles,
    );
    screenFiles.afterRefresh = primer.completePendingPhotoReplace;
    salud = SaludCompletaController(
      repo: repo,
      documentStore: docs,
      roster: roster,
      actor: actor,
      householdFiles: screenFiles,
    );
    incidents = IncidentsController(
      repo: repo,
      roster: roster,
      actor: actor,
      householdFiles: screenFiles,
    );
    careTasks = CareTasksController(repo: repo, roster: roster, actor: actor);
    history = HistoryController(feed: HouseholdHistoryFeed());
    expenses = ExpensesController(repo: repo, actor: actor);
    services = ServicesController(repo: repo, actor: actor);
    softGate = FeatureSoftGateController(
      repo: repo,
      sync: sync,
      afterCatalogSync: applyCatalogCap,
    );
  }

  /// After auth: ensure household for the session user, bind IDs + bearer. REQ-AUTH-001
  static Future<HouseholdWebBootstrap> forSession({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
  }) async {
    assert(session.userId.value.isNotEmpty, 'pre: userId');
    final participantId = ParticipantId('p-${session.userId.value}');
    final householdId = await _resolveHouseholdId(
      prior: prior,
      session: session,
      participantId: participantId,
    );
    assert(householdId.value.isNotEmpty, 'post: householdId');
    final rebound = HouseholdWebBootstrap(
      database: prior.db,
      apiBase: kMuruApiBase,
      session: session,
      householdId: householdId,
      participantId: participantId,
    );
    rebound.repo.assignHouseholdPlan(session.planTier ?? PlanTier.free);
    return rebound;
  }

  /// Catalog file cap for browser store and upload. REQ-DOC-007 / REQ-PLAN-004
  Future<void> applyCatalogCap() async {
    final bytes = await repo.localDocumentByteLimit();
    docs.applyLimit(StorageBytes(bytes));
    webFiles.upload.applyMaxFileSizeBytes(StorageBytes(bytes));
    assert(docs.limit.value == bytes, 'post: catalog limit');
  }

  /// Catalog file cap for browser store and upload. REQ-DOC-007
  Future<void> applyCatalogLimits() async {
    await applyCatalogCap();
    var flushWrites = true;
    try {
      await pushSessionPets();
    } catch (_) {
      flushWrites = false;
    }
    await webFiles.refreshListed(flushWrites: flushWrites);
  }

  Future<void> pushSessionPets() async {
    final hid = cimientos.householdId;
    await sync.pushLocalPetsToRemote(
      localHouseholdIds: [
        HouseholdId('h-pp'),
        HouseholdId('h-sc'),
        HouseholdId('h-inc'),
      ],
      remoteHouseholdId: hid,
    );
    await sync.pushPrimerProducto(hid);
    await sync.pushSaludCompleta(hid);
    await sync.pushIncidents(hid);
  }

  static Future<HouseholdId> _resolveHouseholdId({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
    required ParticipantId participantId,
  }) async {
    final membership = await prior.repo.householdForUser(session.userId);
    if (session.householdId != null && membership == null) {
      await _bindApiHousehold(
        prior: prior,
        session: session,
        householdId: session.householdId!,
        participantId: participantId,
      );
      return session.householdId!;
    }
    if (membership != null) return membership;
    return _createLocalOwnerHousehold(
      prior: prior,
      session: session,
      participantId: participantId,
    );
  }

  static Future<void> _bindApiHousehold({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
    required HouseholdId householdId,
    required ParticipantId participantId,
  }) async {
    final hash = await _requirePasswordHash(prior, session.userId);
    final isOwner = session.isOwner ?? true;
    if (isOwner) {
      await _bindOwner(
        prior: prior,
        session: session,
        householdId: householdId,
        participantId: participantId,
        hash: hash,
      );
      return;
    }
    await _bindMember(
      prior: prior,
      session: session,
      householdId: householdId,
      participantId: participantId,
    );
  }

  static Future<void> _bindOwner({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
    required HouseholdId householdId,
    required ParticipantId participantId,
    required PasswordHash hash,
  }) async {
    final existingHh = await prior.repo.getHousehold(householdId);
    if (existingHh == null) {
      await prior.repo.createHouseholdWithOwner(
        userId: session.userId,
        email: session.email,
        householdId: householdId,
        participantId: participantId,
        passwordHash: hash,
      );
      return;
    }
    final role = existingHh.ownerUserId == session.userId
        ? MemberRole.owner
        : MemberRole.member;
    await prior.repo.addMember(
      participantId: participantId,
      householdId: householdId,
      userId: session.userId,
      email: session.email,
      role: role,
    );
  }

  static Future<void> _bindMember({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
    required HouseholdId householdId,
    required ParticipantId participantId,
  }) async {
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

  static Future<HouseholdId> _createLocalOwnerHousehold({
    required HouseholdWebBootstrap prior,
    required AuthSession session,
    required ParticipantId participantId,
  }) async {
    final householdId = HouseholdId('h-${session.userId.value}');
    final hash = await _requirePasswordHash(prior, session.userId);
    await prior.repo.createHouseholdWithOwner(
      userId: session.userId,
      email: session.email,
      householdId: householdId,
      participantId: participantId,
      passwordHash: hash,
    );
    return householdId;
  }

  static Future<PasswordHash> _requirePasswordHash(
    HouseholdWebBootstrap prior,
    UserId userId,
  ) async {
    final hash = (await prior.repo.getUser(userId))?.passwordHash;
    if (hash == null) {
      throw StateError(
        'authenticated user is missing passwordHash — register/login first',
      );
    }
    return hash;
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
  late final HouseholdWebFileClient webFiles;
  late final WebHouseholdScreenFiles screenFiles;
  late final HouseholdWebZipExporter zip;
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
