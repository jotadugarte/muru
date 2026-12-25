import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PLAN-003 — closed vocabulary + missing key ⇒ false; unkeyed ungated.
void main() {
  group('FeatureFlagKey vocabulary [REQ-PLAN-003]', () {
    test('[REQ-PLAN-003] accepts closed keys ai and plusPermissions', () {
      expect(FeatureFlagKey.ai.wire, 'ai');
      expect(FeatureFlagKey.plusPermissions.wire, 'plusPermissions');
      expect(FeatureFlagKey.closedVocabulary, {'ai', 'plusPermissions'});
    });

    test('[REQ-PLAN-003] rejects pets stub and unknown keys from vocabulary parse', () {
      expect(
        () => FeatureFlagKey.parse('pets'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => FeatureFlagKey.parse('salud'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => FeatureFlagKey.parse('incidents'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('PlanFeatureEntitlements honouring [REQ-PLAN-003]', () {
    test('[REQ-PLAN-003] missing keyed flag in valid snapshot ⇒ false', () {
      final entitlements = PlanFeatureEntitlements(
        features: const {'plusPermissions': true},
      );
      expect(entitlements.isEnabled(FeatureFlagKey.ai), isFalse);
      expect(entitlements.isEnabled(FeatureFlagKey.plusPermissions), isTrue);
    });

    test('[REQ-PLAN-003] explicit false disables keyed feature', () {
      final entitlements = PlanFeatureEntitlements(
        features: const {'ai': false, 'plusPermissions': false},
      );
      expect(entitlements.isEnabled(FeatureFlagKey.ai), isFalse);
      expect(entitlements.isEnabled(FeatureFlagKey.plusPermissions), isFalse);
    });

    test('[REQ-PLAN-003] unkeyed modules remain allowed regardless of feature map', () {
      final entitlements = PlanFeatureEntitlements(features: const {});
      expect(entitlements.isUnkeyedModuleAllowed('salud'), isTrue);
      expect(entitlements.isUnkeyedModuleAllowed('incidents'), isTrue);
    });

    test('[REQ-PLAN-003] tier feature map round-trips closed keys only', () {
      final tier = DomainPlanTierConfig(
        id: PlanTier.familyAi,
        maxSeats: 4,
        maxLocalDocumentBytes: 5 * 1024 * 1024,
        maxPets: 3,
        features: const {'ai': true, 'plusPermissions': false, 'pets': true},
      );
      expect(tier.featureMapForCache(), {
        'ai': true,
        'plusPermissions': false,
      });
      expect(tier.featureMapForCache().containsKey('pets'), isFalse);
    });
  });
}
