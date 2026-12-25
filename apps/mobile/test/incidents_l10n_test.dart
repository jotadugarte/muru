import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// REQ-INC-005 / INC-L10N=A — kind keys resolve in es+en
void main() {
  testWidgets('[REQ-INC-005] kind labels resolve for en and es', (tester) async {
    late AppLocalizations en;
    late AppLocalizations es;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) {
            en = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      IncidentsController.kindLabel(en, IncidentKindCode.vomit),
      'Vomit',
    );
    expect(
      IncidentsController.kindLabel(en, IncidentKindCode.didNotEat),
      'Did not eat',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Builder(
          builder: (context) {
            es = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      IncidentsController.kindLabel(es, IncidentKindCode.vomit),
      'Vómito',
    );
    expect(
      IncidentsController.kindLabel(es, IncidentKindCode.didNotEat),
      'No comió',
    );
  });
}
