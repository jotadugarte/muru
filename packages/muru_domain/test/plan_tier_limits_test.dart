import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-PLAN-002 — editable limits including maxPets.
void main() {
  group('DomainPlanTierConfig limits [REQ-PLAN-002]', () {
    test('[REQ-PLAN-002] carries maxSeats, maxLocalDocumentBytes, and maxPets', () {
      final tier = DomainPlanTierConfig(
        id: PlanTier.family,
        maxSeats: 4,
        maxLocalDocumentBytes: 8 * 1024 * 1024,
        maxPets: 5,
        features: const {'ai': false, 'plusPermissions': false},
      );
      expect(tier.maxSeats, 4);
      expect(tier.maxLocalDocumentBytes, 8 * 1024 * 1024);
      expect(tier.maxPets, 5);
    });

    test('[REQ-PLAN-002] rejects non-positive limits', () {
      expect(
        () => DomainPlanTierConfig(
          id: PlanTier.free,
          maxSeats: 0,
          maxLocalDocumentBytes: 1024,
          maxPets: 1,
          features: const {},
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => DomainPlanTierConfig(
          id: PlanTier.free,
          maxSeats: 2,
          maxLocalDocumentBytes: 1024,
          maxPets: 0,
          features: const {},
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
