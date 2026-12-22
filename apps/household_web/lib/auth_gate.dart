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
  });

  final CaregiverAuthService auth;
  final InviteService invites;
  final void Function(AuthSession session) onAuthenticated;
  final String? initialInviteToken;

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
  void dispose() {
    _email.dispose();
    _password.dispose();
    _inviteCode.dispose();
    _resetToken.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Müru — entrar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.initialInviteToken != null)
            Text('Invite link: ${widget.initialInviteToken}',
                key: const Key('invite-link-banner')),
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
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('auth-login'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final session = await widget.auth.login(
                        emailAddress: EmailAddress(_email.text),
                        password: _password.text,
                      );
                      if (session == null) {
                        setState(() => _status = 'Login failed');
                        return;
                      }
                      widget.onAuthenticated(session);
                    }),
            child: const Text('Login'),
          ),
          FilledButton(
            key: const Key('auth-register'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final session = await widget.auth.registerWithPassword(
                        userId: UserId('u-${_email.text.hashCode}'),
                        emailAddress: EmailAddress(_email.text),
                        password: _password.text,
                      );
                      widget.onAuthenticated(session);
                    }),
            child: const Text('Create account'),
          ),
          FilledButton(
            key: const Key('auth-accept-invite'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final userId = UserId('u-${_email.text.hashCode}');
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
                      if (session != null) widget.onAuthenticated(session);
                    }),
            child: const Text('Accept invite'),
          ),
          FilledButton(
            key: const Key('auth-request-reset'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final token = await widget.auth.requestPasswordReset(
                        emailAddress: EmailAddress(_email.text),
                      );
                      _resetToken.text = token.value;
                      setState(() => _status = 'Reset link sent (open in browser)');
                    }),
            child: const Text('Forgot password'),
          ),
          TextField(
            controller: _resetToken,
            decoration: const InputDecoration(labelText: 'Reset token'),
            key: const Key('auth-reset-token'),
          ),
          FilledButton(
            key: const Key('auth-complete-reset'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                      final session = await widget.auth.completePasswordReset(
                        token: PasswordResetToken(_resetToken.text),
                        newPassword: _password.text,
                      );
                      if (session == null) {
                        setState(() => _status = 'Reset failed');
                        return;
                      }
                      widget.onAuthenticated(session);
                    }),
            child: const Text('Set new password'),
          ),
          if (_status.isNotEmpty) Text('Status: $_status', key: const Key('auth-status')),
        ],
      ),
    );
  }
}
