import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

import 'app_bootstrap.dart';
import 'auth_gate.dart';
import 'household_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = HouseholdWebBootstrap();
  await boot.sync.syncPlanCatalog();
  runApp(HouseholdWebApp(boot: boot));
}

class HouseholdWebApp extends StatefulWidget {
  const HouseholdWebApp({super.key, required this.boot, this.inviteToken});
  final HouseholdWebBootstrap boot;
  final String? inviteToken;

  @override
  State<HouseholdWebApp> createState() => _HouseholdWebAppState();
}

class _HouseholdWebAppState extends State<HouseholdWebApp> {
  AuthSession? _session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _session == null
          ? AuthGate(
              auth: widget.boot.auth,
              invites: widget.boot.invites,
              initialInviteToken: widget.inviteToken,
              onAuthenticated: (s) => setState(() => _session = s),
            )
          : HouseholdShell(
              cimientos: widget.boot.cimientos,
              primer: widget.boot.primer,
              salud: widget.boot.salud,
              incidents: widget.boot.incidents,
              careTasks: widget.boot.careTasks,
              history: widget.boot.history,
              expenses: widget.boot.expenses,
              services: widget.boot.services,
              softGate: widget.boot.softGate,
            ),
    );
  }
}
