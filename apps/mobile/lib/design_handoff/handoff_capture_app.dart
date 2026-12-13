import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/care_tasks_flow.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_mobile/design_handoff/handoff_placeholders.dart';
import 'package:muru_mobile/design_handoff/png_capture.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';
import 'package:muru_mobile/expenses_flow.dart';
import 'package:muru_mobile/feature_soft_gate_flow.dart';
import 'package:muru_mobile/history_flow.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';
import 'package:muru_mobile/services_flow.dart';
import 'package:muru_sync/muru_sync.dart';

/// Capture chrome: phone frame + optional empty/error banner (DH-5=B).
class HandoffCaptureApp extends StatelessWidget {
  const HandoffCaptureApp({
    super.key,
    required this.entry,
    required this.home,
  });

  final ScreenCatalogEntry entry;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: Locale(entry.locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(
        child: SizedBox(
          width: 390,
          height: 844,
          child: RepaintBoundary(
            key: handoffCaptureKey,
            child: Column(
              children: [
                if (entry.state == HandoffStateKind.empty ||
                    entry.state == HandoffStateKind.error)
                  HandoffStateBanner(state: entry.state),
                Expanded(child: home),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Builds seeded mobile Homes for ScreenCatalog capture.
class HandoffMobileFactory {
  HandoffMobileFactory();

  final List<MuruDatabase> _dbs = [];

  Future<void> dispose() async {
    for (final db in _dbs) {
      await db.close();
    }
    _dbs.clear();
  }

  Future<Widget> buildHome(ScreenCatalogEntry entry) async {
    assert(entry.surface == HandoffSurface.mobile, 'pre: mobile');
    final db = MuruDatabase.memory();
    _dbs.add(db);
    final repo = CimientosRepository(db);
    switch (entry.module) {
      case 'cimientos':
        return _cimientos(repo, entry);
      case 'primer':
        return _primer(repo, entry);
      case 'salud':
        return _salud(repo, entry);
      case 'incidents':
        return _incidents(repo, entry);
      case 'care_tasks':
        return _care(repo, entry);
      case 'history':
        return _history(entry);
      case 'expenses':
        return _expenses(repo, entry);
      case 'services':
        return _services(repo, entry);
      case 'soft_gate':
        return _softGate(repo, entry);
      default:
        throw UnsupportedError('unknown module ${entry.module}');
    }
  }

  Widget _cimientos(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = CimientosFlowController(
      repo: repo,
      invites: InviteService(
        repo: repo,
        email: FakeEmailDelivery(),
        sms: FakeSmsDelivery(),
      ),
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
      deepLinks: MagicLinkDeepLinkStub(),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'need-household',
      HandoffStateKind.error => 'sync-error',
      _ => 'household-ready',
    };
    return CimientosHome(controller: c);
  }

  Widget _primer(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = PrimerProductoController(
      repo: repo,
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: LocalDocumentStore(limit: StorageBytes(1024 * 1024)),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'need-pet',
      HandoffStateKind.error => 'archive-quota-error',
      _ => 'profile-saved',
    };
    return PrimerProductoHome(controller: c);
  }

  Widget _salud(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = SaludCompletaController(
      repo: repo,
      documentStore: LocalDocumentStore(limit: StorageBytes(1000)),
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 3),
      actor: ParticipantId('p-sc'),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'need-pet',
      HandoffStateKind.error => 'salud-readonly',
      _ => 'weight-saved',
    };
    return SaludCompletaHome(controller: c);
  }

  Widget _incidents(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = IncidentsController(
      repo: repo,
      roster: PetRoster(householdId: HouseholdId('h-inc'), maxActivePets: 3),
      actor: ParticipantId('p-inc'),
    );
    if (entry.state == HandoffStateKind.prompt) {
      c.feedingPromptVisible = true;
      c.status = 'feeding-prompt';
    } else {
      c.status = switch (entry.state) {
        HandoffStateKind.empty => 'need-pet',
        HandoffStateKind.error => 'need-other-note',
        _ => 'incident-saved',
      };
    }
    return IncidentsHome(controller: c);
  }

  Widget _care(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = CareTasksController(
      repo: repo,
      roster: PetRoster(householdId: HouseholdId('h-care'), maxActivePets: 3),
      actor: ParticipantId('p-care'),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'need-pet',
      HandoffStateKind.error => 'care-readonly',
      _ => 'care-completed',
    };
    return CareTasksHome(controller: c);
  }

  Widget _history(ScreenCatalogEntry entry) {
    final empty = entry.state == HandoffStateKind.empty;
    final c = HistoryController(
      feed: HouseholdHistoryFeed(
        incidents: empty
            ? const []
            : [
                Incident(
                  id: IncidentId('i1'),
                  petId: PetId('a'),
                  author: ParticipantId('p1'),
                  kind: IncidentKindCode.vomit,
                  occurredAt: DateTime.utc(2026, 12, 12),
                ),
              ],
        clinicalNotes: const [],
      ),
    );
    c.status = empty ? 'empty-feed' : 'clinical-off';
    return HistoryHome(controller: c);
  }

  Widget _expenses(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = ExpensesController(
      repo: repo,
      actor: ParticipantId('p-exp'),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'need-currency',
      HandoffStateKind.error => 'need-currency',
      _ => 'expense-saved-total-10',
    };
    return ExpensesHome(controller: c);
  }

  Widget _services(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = ServicesController(
      repo: repo,
      actor: ParticipantId('p-svc'),
    );
    c.status = switch (entry.state) {
      HandoffStateKind.stub => 'no-marketplace',
      HandoffStateKind.empty => 'household-ready',
      HandoffStateKind.error => 'no-booking-url',
      _ => 'contact-saved',
    };
    return ServicesHome(controller: c);
  }

  Widget _softGate(CimientosRepository repo, ScreenCatalogEntry entry) {
    final c = FeatureSoftGateController(
      repo: repo,
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
      householdTier: PlanTier.free,
    );
    c.status = switch (entry.state) {
      HandoffStateKind.empty => 'idle',
      HandoffStateKind.error => 'soft-gated-ai',
      _ => 'entered-ai',
    };
    return FeatureSoftGateHome(controller: c);
  }
}
