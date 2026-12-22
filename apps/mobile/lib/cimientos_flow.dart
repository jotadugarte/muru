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
  });

  final CimientosRepository repo;
  final InviteService invites;
  final SyncClient sync;
  final MagicLinkDeepLinkStub deepLinks;

  String? inviteCode;
  String? status;

  Future<void> createHousehold() async {
    await repo.createHouseholdWithOwner(
      userId: UserId('u-owner'),
      email: EmailAddress('owner@muru.app'),
      householdId: HouseholdId('h-flow'),
      participantId: ParticipantId('p-owner'),
      passwordHash: PasswordHash('fixture\$test'),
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
    final issued = await invites.issue(
      householdId: HouseholdId('h-flow'),
      actor: UserId('u-owner'),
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
    await sync.pushLocalHousehold(HouseholdId('h-flow'));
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
