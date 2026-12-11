/// Remote plan catalog. REQ-PLAN-001 / O4=B
class PlanTierConfig {
  const PlanTierConfig({
    required this.id,
    required this.maxSeats,
    required this.features,
  });
  final String id;
  final int maxSeats;
  final Map<String, bool> features;

  Map<String, Object?> toJson() => {
        'id': id,
        'maxSeats': maxSeats,
        'features': features,
      };
}

class PlanCatalog {
  const PlanCatalog({required this.tiers});
  final List<PlanTierConfig> tiers;

  Map<String, Object?> toJson() => {
        'tiers': [for (final t in tiers) t.toJson()],
      };
}

class PlanCatalogService {
  static PlanCatalog defaultCatalog() {
    return const PlanCatalog(
      tiers: [
        PlanTierConfig(
          id: 'free',
          maxSeats: 2,
          features: {'pets': true, 'ai': false, 'plusPermissions': false},
        ),
        PlanTierConfig(
          id: 'family',
          maxSeats: 4,
          features: {'pets': true, 'ai': false, 'plusPermissions': false},
        ),
        PlanTierConfig(
          id: 'familyAi',
          maxSeats: 4,
          features: {'pets': true, 'ai': true, 'plusPermissions': false},
        ),
        PlanTierConfig(
          id: 'familyPlus',
          maxSeats: 6,
          features: {'pets': true, 'ai': true, 'plusPermissions': true},
        ),
      ],
    );
  }
}
