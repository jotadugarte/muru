// [BM-062] empty/error handoff placeholders
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_mobile/design_handoff/handoff_placeholders.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// Minimal empty/error placeholders — DH-5=B
void main() {
  testWidgets('empty and error banners show localized copy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Column(
            children: [
              HandoffStateBanner(state: HandoffStateKind.empty),
              HandoffStateBanner(state: HandoffStateKind.error),
            ],
          ),
        ),
      ),
    );
    expect(find.text('EMPTY'), findsOneWidget);
    expect(find.text('ERROR'), findsOneWidget);
    expect(find.textContaining('vacío'), findsOneWidget);
    expect(find.textContaining('error'), findsOneWidget);
  });
}
