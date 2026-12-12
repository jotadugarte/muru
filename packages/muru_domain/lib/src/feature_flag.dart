import 'value_objects.dart';

/// Closed paywall feature key. REQ-PLAN-003 / PAY-8=A
class FeatureFlagKey {
  const FeatureFlagKey._(this.wire);

  final String wire;

  static const ai = FeatureFlagKey._('ai');
  static const plusPermissions = FeatureFlagKey._('plusPermissions');

  static const Set<String> closedVocabulary = {
    'ai',
    'plusPermissions',
  };

  static const List<FeatureFlagKey> values = [ai, plusPermissions];

  static FeatureFlagKey parse(String raw) {
    assert(raw.trim().isNotEmpty, 'pre: FeatureFlagKey wire non-empty');
    for (final key in values) {
      if (key.wire == raw) {
        assert(closedVocabulary.contains(key.wire), 'post: in vocabulary');
        return key;
      }
    }
    throw ArgumentError('Unknown FeatureFlagKey: $raw');
  }

  @override
  bool operator ==(Object other) =>
      other is FeatureFlagKey && other.wire == wire;

  @override
  int get hashCode => wire.hashCode;
}

/// Honour feature maps from a valid catalog snapshot. REQ-PLAN-003
class PlanFeatureEntitlements {
  PlanFeatureEntitlements({required Map<String, bool> features})
      : features = Map<String, bool>.unmodifiable(features);

  final Map<String, bool> features;

  bool isEnabled(FeatureFlagKey key) {
    assert(FeatureFlagKey.closedVocabulary.contains(key.wire), 'pre: closed');
    return features[key.wire] == true;
  }

  /// Modules without a vocabulary key stay ungated (Salud / Incidents).
  bool isUnkeyedModuleAllowed(String moduleId) {
    assert(moduleId.trim().isNotEmpty, 'pre: module id');
    final allowed = !FeatureFlagKey.closedVocabulary.contains(moduleId);
    assert(allowed == true || FeatureFlagKey.closedVocabulary.contains(moduleId),
        'post: keyed modules are not unkeyed-allowed');
    return allowed;
  }
}

/// Domain view of one catalog tier (limits + features). REQ-PLAN-002/003
class DomainPlanTierConfig {
  DomainPlanTierConfig({
    required this.id,
    required this.maxSeats,
    required this.maxLocalDocumentBytes,
    required this.maxPets,
    required Map<String, bool> features,
  }) : features = Map<String, bool>.unmodifiable(features) {
    assert(maxSeats > 0, 'pre: maxSeats > 0');
    assert(maxLocalDocumentBytes > 0, 'pre: maxLocalDocumentBytes > 0');
    assert(maxPets > 0, 'pre: maxPets > 0');
  }

  final PlanTier id;
  final int maxSeats;
  final int maxLocalDocumentBytes;
  final int maxPets;
  final Map<String, bool> features;

  /// Drop non-vocabulary keys (e.g. legacy `pets` stub) for client cache.
  Map<String, bool> featureMapForCache() {
    final out = <String, bool>{};
    for (final key in FeatureFlagKey.values) {
      final value = features[key.wire];
      if (value != null) {
        out[key.wire] = value;
      }
    }
    assert(
      out.keys.every(FeatureFlagKey.closedVocabulary.contains),
      'post: closed keys only',
    );
    return Map<String, bool>.unmodifiable(out);
  }

  PlanFeatureEntitlements entitlements() =>
      PlanFeatureEntitlements(features: featureMapForCache());
}
