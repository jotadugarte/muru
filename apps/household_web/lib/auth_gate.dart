import 'dart:math';

import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_domain/muru_domain.dart';

/// Login / register / invite-code / reset entry. REQ-AUTH-002 / REQ-AUTH-003 / REQ-WEB-001
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.invites,
    required this.onAuthenticated,
    this.initialInviteToken,
    this.initialResetToken,
  });

  final CaregiverAuthService auth;
  final InviteService invites;
  final void Function(AuthSession session) onAuthenticated;
  final String? initialInviteToken;
  final String? initialResetToken;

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

  @override
  void initState() {
    super.initState();
    final invite = widget.initialInviteToken;
    if (invite != null && invite.isNotEmpty) {
      _inviteCode.text = invite;
    }
    final reset = widget.initialResetToken;
    if (reset != null && reset.isNotEmpty) {
      _resetToken.text = reset;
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

  Future<void> _login() async {
    final session = await widget.auth.login(
      emailAddress: EmailAddress(_email.text),
      password: _password.text,
    );
    if (session == null) {
      setState(() => _status = 'Login failed');
      return;
    }
    widget.onAuthenticated(session);
  }

  Future<void> _register() async {
    final session = await widget.auth.registerWithPassword(
      userId: _newUserId(),
      emailAddress: EmailAddress(_email.text),
      password: _password.text,
    );
    widget.onAuthenticated(session);
  }

  Future<void> _acceptInvite() async {
    final userId = _newUserId();
    await widget.invites.accept(
      code: InviteCode(_inviteCode.text),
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
    widget.onAuthenticated(session);
  }

  Future<void> _requestReset() async {
    final token = await widget.auth.requestPasswordReset(
      emailAddress: EmailAddress(_email.text),
    );
    _resetToken.text = token.value;
    setState(() => _status = 'Reset link sent (open in browser)');
  }

  Future<void> _completeReset() async {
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
            'Invite link: ${widget.initialInviteToken}',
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
        TextField(
          controller: _resetToken,
          decoration: const InputDecoration(labelText: 'Reset token'),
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
