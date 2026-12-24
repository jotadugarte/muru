import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

import 'app_bootstrap.dart';
import 'auth_gate.dart';
import 'household_shell.dart';

/// Parses invite/reset deep links from the browser URL. REQ-AUTH-003 / REQ-WEB-001
({String? inviteToken, String? resetToken}) parseHouseholdWebLaunchUri(
  Uri uri,
) {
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
  return (inviteToken: token, resetToken: null);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = HouseholdWebBootstrap();
  await boot.sync.syncPlanCatalog();
  await boot.applyCatalogLimits();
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
  late HouseholdWebBootstrap _boot = widget.boot;
  bool _binding = false;

  Future<void> _onAuthenticated(AuthSession session) async {
    setState(() => _binding = true);
    final rebound = await HouseholdWebBootstrap.forSession(
      prior: _boot,
      session: session,
    );
    await rebound.applyCatalogLimits();
    if (!mounted) return;
    setState(() {
      _boot = rebound;
      _session = session;
      _binding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _binding
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _session == null
          ? AuthGate(
              auth: _boot.auth,
              invites: _boot.invites,
              initialInviteToken: widget.inviteToken,
              initialResetToken: widget.resetToken,
              onAuthenticated: _onAuthenticated,
            )
          : HouseholdShell(
              cimientos: _boot.cimientos,
              primer: _boot.primer,
              salud: _boot.salud,
              incidents: _boot.incidents,
              careTasks: _boot.careTasks,
              history: _boot.history,
              expenses: _boot.expenses,
              services: _boot.services,
              softGate: _boot.softGate,
              zip: _boot.zip,
              files: _boot.webFiles,
              petArchived: (petId) async =>
                  (await _boot.repo.getPetProfile(petId))?.archived ?? false,
              beforeWrite: _boot.pushSessionPets,
              afterDelete: (id) async {
                await _boot.repo.deleteLocalDocumentMeta(id);
                _boot.salud.labs.markAttachmentMissing(id);
              },
            ),
    );
  }
}
