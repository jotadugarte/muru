import 'dart:convert';

import 'package:http/http.dart' as http;

/// Admin API port for Flutter Web console. REQ-ADMIN-001 / REQ-PLAN-002
class AdminTierDraft {
  AdminTierDraft({
    required this.id,
    required this.maxSeats,
    required this.maxLocalDocumentBytes,
    required this.maxPets,
    this.maxFileSizeBytes = 10 * 1024 * 1024,
    this.uploadPaceFiles = 20,
    this.uploadPaceWindowMinutes = 10,
    required this.ai,
    required this.plusPermissions,
  });

  String id;
  int maxSeats;
  int maxLocalDocumentBytes;
  int maxPets;
  int maxFileSizeBytes;
  int uploadPaceFiles;
  int uploadPaceWindowMinutes;
  bool ai;
  bool plusPermissions;

  Map<String, Object?> toJson() => {
        'maxSeats': maxSeats,
        'maxLocalDocumentBytes': maxLocalDocumentBytes,
        'maxPets': maxPets,
        'maxFileSizeBytes': maxFileSizeBytes,
        'uploadPaceFiles': uploadPaceFiles,
        'uploadPaceWindowMinutes': uploadPaceWindowMinutes,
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
      maxFileSizeBytes: json['maxFileSizeBytes'] is int
          ? json['maxFileSizeBytes']! as int
          : 10 * 1024 * 1024,
      uploadPaceFiles:
          json['uploadPaceFiles'] is int ? json['uploadPaceFiles']! as int : 20,
      uploadPaceWindowMinutes: json['uploadPaceWindowMinutes'] is int
          ? json['uploadPaceWindowMinutes']! as int
          : 10,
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

/// Real HTTP client for Dart Frog admin + public catalog. REQ-ADMIN-001
class HttpAdminApiClient implements AdminApiClient {
  HttpAdminApiClient({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    assert(email.isNotEmpty, 'pre: email');
    final response = await _client.post(
      _uri('/admin/login'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode != 200) {
      throw StateError('invalid_credentials');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final token = body['token'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('missing_token');
    }
    return token;
  }

  @override
  Future<List<AdminTierDraft>> fetchCatalog() async {
    final response = await _client.get(_uri('/plan/catalog'));
    if (response.statusCode != 200) {
      throw StateError('catalog_fetch_failed');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final tiers = body['tiers'] as List<dynamic>;
    return [
      for (final raw in tiers)
        AdminTierDraft.fromJson(Map<String, Object?>.from(raw as Map)),
    ];
  }

  @override
  Future<void> saveTier(AdminTierDraft tier, {required String token}) async {
    assert(token.isNotEmpty, 'pre: token');
    final response = await _client.put(
      _uri('/admin/plan/tiers/${tier.id}'),
      headers: {
        'content-type': 'application/json',
        'authorization': 'Bearer $token',
      },
      body: jsonEncode(tier.toJson()),
    );
    if (response.statusCode != 200) {
      throw StateError('save_failed');
    }
  }
}
