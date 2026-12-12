// [BM-061] caregiver title l10n
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_mobile/feature_soft_gate_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';
import 'package:muru_sync/muru_sync.dart';

/// Thin l10n for hard-coded caregiver titles — DH-FC-1=A
void main() {
  Future<void> pumpLocale(
    WidgetTester tester,
    Locale locale,
    Widget home,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
  }

  testWidgets('primer / salud / cimientos / soft-gate titles resolve es+en',
      (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);

    final primer = PrimerProductoController(
      repo: repo,
      calendarPush: ExternalCalendarPushService(
        google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
        apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
      ),
      documentStore: LocalDocumentStore(limit: StorageBytes(1000)),
    );
    final salud = SaludCompletaController(
      repo: repo,
      documentStore: LocalDocumentStore(limit: StorageBytes(1000)),
      roster: PetRoster(householdId: HouseholdId('h'), maxActivePets: 3),
      actor: ParticipantId('p'),
    );
    final cimientos = CimientosFlowController(
      repo: repo,
      invites: InviteService(
        repo: repo,
        email: FakeEmailDelivery(),
        sms: FakeSmsDelivery(),
      ),
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
      deepLinks: MagicLinkDeepLinkStub(),
    );
    final soft = FeatureSoftGateController(
      repo: repo,
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
    );

    await pumpLocale(tester, const Locale('es'), PrimerProductoHome(controller: primer));
    expect(find.text('Müru · Primer producto'), findsOneWidget);

    await pumpLocale(tester, const Locale('es'), SaludCompletaHome(controller: salud));
    expect(find.text('Müru · Salud completa'), findsOneWidget);

    await pumpLocale(tester, const Locale('es'), CimientosHome(controller: cimientos));
    expect(find.text('Müru'), findsWidgets);

    await pumpLocale(tester, const Locale('en'), FeatureSoftGateHome(controller: soft));
    expect(find.text('Feature soft-gate'), findsOneWidget);

    final es = lookupAppLocalizations(const Locale('es'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(es.handoffEmptyPlaceholder, contains('vacío'));
    expect(en.handoffErrorPlaceholder.toLowerCase(), contains('error'));
  });
}
