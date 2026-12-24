import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_sync/muru_sync.dart';

/// Soft-gate keyed features from cached catalog. REQ-PLAN-004 / PAY-7=A
class FeatureSoftGateController {
  FeatureSoftGateController({
    required this.repo,
    required this.sync,
    this.householdTier = PlanTier.free,
    this.afterCatalogSync,
  });

  final CimientosRepository repo;
  final SyncClient sync;
  PlanTier householdTier;
  final Future<void> Function()? afterCatalogSync;
  String status = 'idle';
  final SoftGatedFeatureStore retained = SoftGatedFeatureStore();

  Future<void> refreshCatalog() async {
    await sync.syncPlanCatalog();
    await afterCatalogSync?.call();
    status = 'catalog-refreshed';
  }

  Future<FeatureSoftGate> gateForHousehold() async {
    final cached = await repo.cachedPlanCatalog();
    final tier = cached.where((t) => t.tier == householdTier);
    final features = tier.isEmpty ? const <String, bool>{} : tier.first.features;
    return FeatureSoftGate(
      entitlements: PlanFeatureEntitlements(features: features),
    );
  }

  Future<bool> mayEnter(FeatureFlagKey key) async {
    final gate = await gateForHousehold();
    return gate.mayEnter(key);
  }

  Future<void> openFeature(FeatureFlagKey key) async {
    retained.retainPayload(key, 'payload-${key.wire}');
    if (!await mayEnter(key)) {
      status = 'soft-gated-${key.wire}';
      return;
    }
    status = 'entered-${key.wire}';
  }
}

class FeatureSoftGateHome extends StatefulWidget {
  const FeatureSoftGateHome({super.key, required this.controller});
  final FeatureSoftGateController controller;

  @override
  State<FeatureSoftGateHome> createState() => _FeatureSoftGateHomeState();
}

class _FeatureSoftGateHomeState extends State<FeatureSoftGateHome> {
  FeatureSoftGateController get c => widget.controller;

  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.appTitleSoftGate ?? 'Feature soft-gate',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Status: ${c.status}'),
          ElevatedButton(
            onPressed: () => _run(c.refreshCatalog),
            child: const Text('Refresh catalog'),
          ),
          ElevatedButton(
            onPressed: () => _run(() => c.openFeature(FeatureFlagKey.ai)),
            child: const Text('Open AI'),
          ),
          ElevatedButton(
            onPressed: () =>
                _run(() => c.openFeature(FeatureFlagKey.plusPermissions)),
            child: const Text('Open Plus permissions'),
          ),
          const Text('Salud / Incidents remain ungated (no feature keys).'),
        ],
      ),
    );
  }
}
