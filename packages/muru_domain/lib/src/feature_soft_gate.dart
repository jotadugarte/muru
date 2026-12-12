import 'feature_flag.dart';

/// Soft-gate keyed features without deleting retained data. REQ-PLAN-004
class FeatureSoftGate {
  FeatureSoftGate({required this.entitlements});

  final PlanFeatureEntitlements entitlements;

  bool mayEnter(FeatureFlagKey key) {
    assert(FeatureFlagKey.closedVocabulary.contains(key.wire), 'pre: closed');
    final allowed = entitlements.isEnabled(key);
    assert(allowed == entitlements.isEnabled(key), 'post: stable read');
    return allowed;
  }
}

/// Retains feature payloads across soft-gate flips (no delete). REQ-PLAN-004
class SoftGatedFeatureStore {
  final Map<String, String> _payloads = {};
  int deleteCount = 0;
  static const int _maxPayloads = 64;

  void retainPayload(FeatureFlagKey key, String payload) {
    assert(_payloads.length < _maxPayloads, 'pre: bounded');
    assert(payload.isNotEmpty, 'pre: payload');
    _payloads[key.wire] = payload;
    assert(_payloads.containsKey(key.wire), 'post: retained');
  }

  String? payloadFor(FeatureFlagKey key) => _payloads[key.wire];
}
