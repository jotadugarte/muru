/// Remote plan catalog. REQ-PLAN-001 / REQ-PLAN-002 / O4=B
class PlanTierConfig {
  const PlanTierConfig({
    required this.id,
    required this.maxSeats,
    required this.maxLocalDocumentBytes,
    required this.maxPets,
    required this.features,
  });
  final String id;
  final int maxSeats;
  final int maxLocalDocumentBytes;
  final int maxPets;
  final Map<String, bool> features;

  Map<String, Object?> toJson() => {
        'id': id,
        'maxSeats': maxSeats,
        'maxLocalDocumentBytes': maxLocalDocumentBytes,
        'maxPets': maxPets,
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
  static const closedFeatureKeys = {'ai', 'plusPermissions'};

  static Map<String, bool> sanitizeFeatures(Map<String, bool> raw) {
    final out = <String, bool>{};
    for (final key in closedFeatureKeys) {
      out[key] = raw[key] == true;
    }
    return Map<String, bool>.unmodifiable(out);
  }

  static PlanCatalog defaultCatalog() {
    return PlanCatalog(
      tiers: [
        PlanTierConfig(
          id: 'free',
          maxSeats: 2,
          maxLocalDocumentBytes: 5 * 1024 * 1024,
          maxPets: 2,
          features: sanitizeFeatures(const {
            'ai': false,
            'plusPermissions': false,
          }),
        ),
        PlanTierConfig(
          id: 'family',
          maxSeats: 4,
          maxLocalDocumentBytes: 5 * 1024 * 1024,
          maxPets: 4,
          features: sanitizeFeatures(const {
            'ai': false,
            'plusPermissions': false,
          }),
        ),
        PlanTierConfig(
          id: 'familyAi',
          maxSeats: 4,
          maxLocalDocumentBytes: 5 * 1024 * 1024,
          maxPets: 4,
          features: sanitizeFeatures(const {
            'ai': true,
            'plusPermissions': false,
          }),
        ),
        PlanTierConfig(
          id: 'familyPlus',
          maxSeats: 6,
          maxLocalDocumentBytes: 10 * 1024 * 1024,
          maxPets: 6,
          features: sanitizeFeatures(const {
            'ai': true,
            'plusPermissions': true,
          }),
        ),
      ],
    );
  }
}
