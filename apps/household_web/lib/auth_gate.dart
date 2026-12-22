import 'dart:math';

import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_domain/muru_domain.dart';

import 'api_auth_client.dart';
import 'app_bootstrap.dart';

/// Login / register / invite-code / reset entry. REQ-AUTH-002 / REQ-AUTH-003 / REQ-WEB-001
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.invites,
    required this.onAuthenticated,
    this.initialInviteToken,
    this.initialResetToken,
    this.apiBase = kMuruApiBase,
  });

  final CaregiverAuthService auth;
  final InviteService invites;
  final void Function(AuthSession session) onAuthenticated;
  final String? initialInviteToken;
  final String? initialResetToken;
  final String apiBase;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _inviteCode = TextEditingController();
  final _resetToken = TextEditingController();
  String _status = '';
  bool _busy = false;
  bool _resetFromEmailLink = false;

  @override
  void initState() {
    super.initState();
    final invite = widget.initialInviteToken;
    if (invite != null && invite.isNotEmpty) {
      // Map ml-CODE launch token → invite code field. D3-8=A
      _inviteCode.text = InviteService.codeFromLaunchToken(invite).value;
    }
    final reset = widget.initialResetToken;
    if (reset != null && reset.isNotEmpty) {
      _resetToken.text = reset;
      _resetFromEmailLink = true;
      _status = 'Reset link opened — set a new password';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _inviteCode.dispose();
    _resetToken.dispose();
    super.dispose();
  }

  UserId _newUserId() {
    final rng = Random.secure();
    return UserId(
      'u-${DateTime.now().toUtc().microsecondsSinceEpoch}-${rng.nextInt(1 << 32)}',
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      await action();
    } catch (e) {
      setState(() => _status = 'Error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<AuthSession> _withApiBearer(AuthSession local, {required bool register}) async {
    final base = widget.apiBase.trim();
    if (base.isEmpty) return local;
    final client = ApiAuthClient(baseUrl: base);
    final token = register
        ? await client.register(email: _email.text, password: _password.text)
        : await client.login(email: _email.text, password: _password.text);
    if (token == null || !token.startsWith('hh-')) {
      throw StateError('API household session required when MURU_API_BASE is set');
    }
    return AuthSession(userId: local.userId, email: local.email, token: token);
  }

  Future<void> _login() async {
    if (_password.text.length < CaregiverPasswordHasher.minPasswordLength) {
      setState(() => _status = 'Password must be at least 8 characters');
      return;
    }
    final session = await widget.auth.login(
      emailAddress: EmailAddress(_email.text),
      password: _password.text,
    );
    if (session == null) {
      setState(() => _status = 'Login failed');
      return;
    }
    widget.onAuthenticated(await _withApiBearer(session, register: false));
  }

  Future<void> _register() async {
    if (_password.text.length < CaregiverPasswordHasher.minPasswordLength) {
      setState(() => _status = 'Password must be at least 8 characters');
      return;
    }
    final session = await widget.auth.registerWithPassword(
      userId: _newUserId(),
      emailAddress: EmailAddress(_email.text),
      password: _password.text,
    );
    widget.onAuthenticated(await _withApiBearer(session, register: true));
  }

  Future<void> _acceptInvite() async {
    if (_password.text.length < CaregiverPasswordHasher.minPasswordLength) {
      setState(() => _status = 'Password must be at least 8 characters');
      return;
    }
    final userId = _newUserId();
    final code = InviteService.codeFromLaunchToken(_inviteCode.text);
    await widget.invites.accept(
      code: code,
      userId: userId,
      email: EmailAddress(_email.text),
      participantId: ParticipantId('p-${userId.value}'),
      password: _password.text,
    );
    final session = await widget.auth.login(
      emailAddress: EmailAddress(_email.text),
      password: _password.text,
    );
    if (session == null) {
      setState(() => _status = 'Invite accepted but login failed');
      return;
    }
    widget.onAuthenticated(await _withApiBearer(session, register: true));
  }

  Future<void> _requestReset() async {
    await widget.auth.requestPasswordReset(
      emailAddress: EmailAddress(_email.text),
    );
    // Never surface the live token in the UI — email carries the link.
    setState(() => _status = 'If that account exists, a reset link was emailed');
  }

  Future<void> _completeReset() async {
    if (!_resetFromEmailLink || _resetToken.text.isEmpty) {
      setState(() => _status = 'Open the reset link from your email');
      return;
    }
    final session = await widget.auth.completePasswordReset(
      token: PasswordResetToken(_resetToken.text),
      newPassword: _password.text,
    );
    if (session == null) {
      setState(() => _status = 'Reset failed');
      return;
    }
    widget.onAuthenticated(session);
  }

  List<Widget> _formFields() => [
        if (widget.initialInviteToken != null)
          Text(
            'Invite link ready — enter email + password, then Accept invite',
            key: const Key('invite-link-banner'),
          ),
        TextField(
          controller: _email,
          decoration: const InputDecoration(labelText: 'Email'),
          key: const Key('auth-email'),
        ),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
          key: const Key('auth-password'),
        ),
        TextField(
          controller: _inviteCode,
          decoration: const InputDecoration(labelText: 'Invite code'),
          key: const Key('auth-invite-code'),
        ),
        if (_resetFromEmailLink)
          TextField(
            controller: _resetToken,
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Reset token (from email)'),
            key: const Key('auth-reset-token'),
          ),
      ];

  List<Widget> _actionButtons() => [
        FilledButton(
          key: const Key('auth-login'),
          onPressed: _busy ? null : () => _run(_login),
          child: const Text('Login'),
        ),
        FilledButton(
          key: const Key('auth-register'),
          onPressed: _busy ? null : () => _run(_register),
          child: const Text('Create account'),
        ),
        FilledButton(
          key: const Key('auth-accept-invite'),
          onPressed: _busy ? null : () => _run(_acceptInvite),
          child: const Text('Accept invite'),
        ),
        FilledButton(
          key: const Key('auth-request-reset'),
          onPressed: _busy ? null : () => _run(_requestReset),
          child: const Text('Forgot password'),
        ),
        if (_resetFromEmailLink)
          FilledButton(
            key: const Key('auth-complete-reset'),
            onPressed: _busy ? null : () => _run(_completeReset),
            child: const Text('Set new password'),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Müru — entrar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._formFields(),
          const SizedBox(height: 12),
          ..._actionButtons(),
          if (_status.isNotEmpty)
            Text('Status: $_status', key: const Key('auth-status')),
        ],
      ),
    );
  }
}
