/// Admin API port for Flutter Web console. REQ-ADMIN-001 / REQ-PLAN-002
class AdminTierDraft {
  AdminTierDraft({
    required this.id,
    required this.maxSeats,
    required this.maxLocalDocumentBytes,
    required this.maxPets,
    required this.ai,
    required this.plusPermissions,
  });

  String id;
  int maxSeats;
  int maxLocalDocumentBytes;
  int maxPets;
  bool ai;
  bool plusPermissions;

  Map<String, Object?> toJson() => {
        'maxSeats': maxSeats,
        'maxLocalDocumentBytes': maxLocalDocumentBytes,
        'maxPets': maxPets,
        'features': {
          'ai': ai,
          'plusPermissions': plusPermissions,
        },
      };

  factory AdminTierDraft.fromJson(Map<String, Object?> json) {
    final features = Map<String, Object?>.from(
      (json['features'] as Map?) ?? const {},
    );
    return AdminTierDraft(
      id: json['id']! as String,
      maxSeats: json['maxSeats']! as int,
      maxLocalDocumentBytes: json['maxLocalDocumentBytes']! as int,
      maxPets: json['maxPets']! as int,
      ai: features['ai'] == true,
      plusPermissions: features['plusPermissions'] == true,
    );
  }
}

abstract class AdminApiClient {
  Future<String> login({required String email, required String password});
  Future<List<AdminTierDraft>> fetchCatalog();
  Future<void> saveTier(AdminTierDraft tier, {required String token});
}

/// In-memory fake for widget/flow tests.
class FakeAdminApiClient implements AdminApiClient {
  FakeAdminApiClient({
    this.validEmail = 'ops@muru.test',
    this.validPassword = 'correct-horse',
  });

  final String validEmail;
  final String validPassword;
  String? token;
  bool failNextSave = false;
  final List<AdminTierDraft> tiers = [
    AdminTierDraft(
      id: 'free',
      maxSeats: 2,
      maxLocalDocumentBytes: 5 * 1024 * 1024,
      maxPets: 2,
      ai: false,
      plusPermissions: false,
    ),
    AdminTierDraft(
      id: 'family',
      maxSeats: 4,
      maxLocalDocumentBytes: 5 * 1024 * 1024,
      maxPets: 4,
      ai: false,
      plusPermissions: false,
    ),
    AdminTierDraft(
      id: 'familyAi',
      maxSeats: 4,
      maxLocalDocumentBytes: 5 * 1024 * 1024,
      maxPets: 4,
      ai: true,
      plusPermissions: false,
    ),
    AdminTierDraft(
      id: 'familyPlus',
      maxSeats: 6,
      maxLocalDocumentBytes: 10 * 1024 * 1024,
      maxPets: 6,
      ai: true,
      plusPermissions: true,
    ),
  ];

  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    assert(email.isNotEmpty, 'pre: email');
    if (email != validEmail || password != validPassword) {
      throw StateError('invalid_credentials');
    }
    token = 'adm_fake_token';
    return token!;
  }

  @override
  Future<List<AdminTierDraft>> fetchCatalog() async =>
      List<AdminTierDraft>.from(tiers);

  @override
  Future<void> saveTier(AdminTierDraft tier, {required String token}) async {
    assert(token.isNotEmpty, 'pre: token');
    if (token != this.token) {
      throw StateError('unauthorized');
    }
    if (failNextSave) {
      failNextSave = false;
      throw StateError('save_failed');
    }
    final idx = tiers.indexWhere((t) => t.id == tier.id);
    assert(idx >= 0, 'pre: known tier');
    tiers[idx] = tier;
  }
}
