import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

import 'app_bootstrap.dart';
import 'auth_gate.dart';
import 'household_shell.dart';

/// Parses invite/reset deep links from the browser URL. REQ-AUTH-003 / REQ-WEB-001
({String? inviteToken, String? resetToken}) parseHouseholdWebLaunchUri(Uri uri) {
  final path = uri.path.toLowerCase();
  final token = uri.queryParameters['token'];
  if (token == null || token.isEmpty) {
    return (inviteToken: null, resetToken: null);
  }
  if (path.contains('reset')) {
    return (inviteToken: null, resetToken: token);
  }
  if (path.contains('invite')) {
    return (inviteToken: token, resetToken: null);
  }
  // Bare ?token= treated as invite when path is root.
  return (inviteToken: token, resetToken: null);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = HouseholdWebBootstrap();
  await boot.sync.syncPlanCatalog();
  final launch = parseHouseholdWebLaunchUri(Uri.base);
  runApp(
    HouseholdWebApp(
      boot: boot,
      inviteToken: launch.inviteToken,
      resetToken: launch.resetToken,
    ),
  );
}

class HouseholdWebApp extends StatefulWidget {
  const HouseholdWebApp({
    super.key,
    required this.boot,
    this.inviteToken,
    this.resetToken,
  });
  final HouseholdWebBootstrap boot;
  final String? inviteToken;
  final String? resetToken;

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
              initialResetToken: widget.resetToken,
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
