import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_sync/muru_sync.dart';

/// Deep-link stub for magic links (implementation risk). REQ-INV-001
class MagicLinkDeepLinkStub {
  String? lastToken;
  void handle(String token) {
    assert(token.isNotEmpty, 'pre: token');
    lastToken = token;
  }
}

/// Minimal Cimientos happy-path surface. REQ-HOG-001 / REQ-INV-001 / REQ-SYNC-001
class CimientosFlowController {
  CimientosFlowController({
    required this.repo,
    required this.invites,
    required this.sync,
    required this.deepLinks,
    HouseholdId? householdId,
    UserId? ownerUserId,
    ParticipantId? ownerParticipantId,
    EmailAddress? ownerEmail,
    this.remoteIssueInvite,
    this.apiBase = const String.fromEnvironment('MURU_API_BASE'),
    this.authToken,
  })  : householdId = householdId ?? HouseholdId('h-flow'),
        ownerUserId = ownerUserId ?? UserId('u-owner'),
        ownerParticipantId = ownerParticipantId ?? ParticipantId('p-owner'),
        ownerEmail = ownerEmail ?? EmailAddress('owner@muru.app');

  final CimientosRepository repo;
  final InviteService invites;
  final SyncClient sync;
  final MagicLinkDeepLinkStub deepLinks;
  final HouseholdId householdId;
  final UserId ownerUserId;
  final ParticipantId ownerParticipantId;
  final EmailAddress ownerEmail;

  /// When set (API deploy), issue via `/auth/invite/issue` for cross-device accept.
  final Future<({String code, String magicToken})?> Function({
    required String inviteeContact,
  })? remoteIssueInvite;

  /// Compile-time API origin; with [authToken], auto-wires remote invite issue.
  final String apiBase;
  final String? authToken;

  String? inviteCode;
  String? status;

  Future<({String code, String magicToken})?> Function({
    required String inviteeContact,
  })? _effectiveRemoteIssue() {
    if (remoteIssueInvite != null) return remoteIssueInvite;
    final base = apiBase.trim();
    final token = authToken?.trim();
    if (base.isEmpty || token == null || token.isEmpty) return null;
    final client = RemoteInviteClient(baseUrl: base);
    return ({required String inviteeContact}) async {
      final issued = await client.issueInvite(
        token: token,
        inviteeContact: inviteeContact,
        inviteePhone: '+5067000',
      );
      if (issued == null) return null;
      return (code: issued.code, magicToken: issued.magicToken);
    };
  }

  Future<void> createHousehold({String password = 'demo-password'}) async {
    final hash = CaregiverPasswordHasher().hash(password);
    await repo.createHouseholdWithOwner(
      userId: ownerUserId,
      email: ownerEmail,
      householdId: householdId,
      participantId: ownerParticipantId,
      passwordHash: hash,
    );
    status = 'household-ready';
  }

  Future<void> showInviteCode() async {
    await repo.cachePlanCatalog([
      CachedPlanTier(tier: PlanTier.free, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ]);
    final remote = _effectiveRemoteIssue();
    if (remote != null) {
      final issued = await remote(inviteeContact: 'join@muru.app');
      if (issued == null) {
        throw StateError('API invite issue failed');
      }
      inviteCode = issued.code;
      deepLinks.handle(issued.magicToken);
      status = 'invite-ready';
      return;
    }
    final issued = await invites.issue(
      householdId: householdId,
      actor: ownerUserId,
      inviteeContact: 'join@muru.app',
      inviteePhone: '+5067000',
    );
    inviteCode = issued.code.value;
    deepLinks.handle(issued.magicLinkToken.value);
    status = 'invite-ready';
  }

  Future<void> acceptInviteAs(UserId userId) async {
    assert(inviteCode != null, 'pre: invite code');
    await invites.accept(
      code: InviteCode(inviteCode!),
      userId: userId,
      email: EmailAddress('${userId.value}@muru.app'),
      participantId: ParticipantId('p-${userId.value}'),
      password: 'invitee-password',
    );
    status = 'accepted';
  }

  Future<void> triggerSync() async {
    await sync.pushLocalHousehold(householdId);
    await sync.pullRemote();
    status = 'synced';
  }
}

class CimientosHome extends StatefulWidget {
  const CimientosHome({super.key, required this.controller});
  final CimientosFlowController controller;

  @override
  State<CimientosHome> createState() => _CimientosHomeState();
}

class _CimientosHomeState extends State<CimientosHome> {
  Future<void> _run(Future<void> Function() action) async {
    await action();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final title = AppLocalizations.of(context)?.appTitleRoot ?? 'Müru';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        children: [
          ElevatedButton(
            onPressed: () => _run(c.createHousehold),
            child: const Text('Create household'),
          ),
          ElevatedButton(
            onPressed: () => _run(c.showInviteCode),
            child: const Text('Show invite code'),
          ),
          ElevatedButton(
            onPressed: () => _run(() => c.acceptInviteAs(UserId('u-join'))),
            child: const Text('Accept invite'),
          ),
          ElevatedButton(
            onPressed: () => _run(c.triggerSync),
            child: const Text('Sync'),
          ),
          if (c.inviteCode != null) Text('Code: ${c.inviteCode}'),
          if (c.status != null) Text('Status: ${c.status}'),
        ],
      ),
    );
  }
}
