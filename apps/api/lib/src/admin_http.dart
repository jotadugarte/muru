import 'package:muru_domain/muru_domain.dart';

import 'admin_auth.dart';
import 'plan_catalog.dart';
import 'plan_catalog_store.dart';

/// Pure handlers for admin HTTP routes (testable without Dart Frog). REQ-ADMIN-001
class AdminHttpHandlers {
  AdminHttpHandlers({
    required this.auth,
    required this.catalog,
  });

  final AdminAuthStore auth;
  final PlanCatalogStore catalog;

  Future<({int status, Map<String, Object?> body})> login({
    required String? email,
    required String? password,
  }) async {
    if (email == null ||
        email.trim().isEmpty ||
        password == null ||
        password.isEmpty) {
      return (status: 400, body: {'error': 'email_and_password_required'});
    }
    final session = await auth.login(
      email: EmailAddress(email),
      password: password,
    );
    if (session == null) {
      return (status: 401, body: {'error': 'invalid_credentials'});
    }
    return (
      status: 200,
      body: {
        'token': session.token,
        'adminUserId': session.adminUserId.value,
        'email': session.email.value,
      },
    );
  }

  Future<({int status, Map<String, Object?> body})> updateTier({
    required String? bearerToken,
    required String tierId,
    required Map<String, Object?> body,
  }) async {
    final session = await auth.sessionForToken(bearerToken ?? '');
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    final parsed = _parseTierUpdate(body);
    if (parsed == null) {
      return (status: 400, body: {'error': 'invalid_body'});
    }
    if (!PlanCatalogStore.knownTierIds.contains(tierId)) {
      return (status: 400, body: {'error': 'unknown_tier'});
    }
    final current = (await catalog.readCatalog())
        .tiers
        .singleWhere((t) => t.id == tierId);
    final caps = _tierCaps(body, current);
    if (!_tierLimitsPositive(parsed, caps)) {
      return (status: 400, body: {'error': 'limits_must_be_positive'});
    }
    final updated = await catalog.updateTier(
      id: tierId,
      maxSeats: parsed.maxSeats,
      maxLocalDocumentBytes: parsed.maxBytes,
      maxPets: parsed.maxPets,
      maxFileSizeBytes: caps.maxFileSize,
      uploadPaceFiles: caps.paceFiles,
      uploadPaceWindowMinutes: caps.paceWindow,
      features: parsed.features,
      updatedBy: session.adminUserId.value,
    );
    return (status: 200, body: updated.toJson());
  }

  ({
    int maxSeats,
    int maxBytes,
    int maxPets,
    Map<String, bool> features
  })? _parseTierUpdate(Map<String, Object?> body) {
    final maxSeats = body['maxSeats'];
    final maxBytes = body['maxLocalDocumentBytes'];
    final maxPets = body['maxPets'];
    final featuresRaw = body['features'];
    if (maxSeats is! int || maxBytes is! int || maxPets is! int) return null;
    if (featuresRaw is! Map) return null;
    return (
      maxSeats: maxSeats,
      maxBytes: maxBytes,
      maxPets: maxPets,
      features: {
        for (final e in featuresRaw.entries) '${e.key}': e.value == true,
      },
    );
  }

  ({int maxFileSize, int paceFiles, int paceWindow}) _tierCaps(
    Map<String, Object?> body,
    PlanTierConfig current,
  ) {
    return (
      maxFileSize: _intOr(body['maxFileSizeBytes'], current.maxFileSizeBytes),
      paceFiles: _intOr(body['uploadPaceFiles'], current.uploadPaceFiles),
      paceWindow: _intOr(
        body['uploadPaceWindowMinutes'],
        current.uploadPaceWindowMinutes,
      ),
    );
  }

  int _intOr(Object? raw, int fallback) => raw is int ? raw : fallback;

  bool _tierLimitsPositive(
    ({int maxSeats, int maxBytes, int maxPets, Map<String, bool> features})
        parsed,
    ({int maxFileSize, int paceFiles, int paceWindow}) caps,
  ) {
    if (parsed.maxSeats <= 0 || parsed.maxBytes <= 0 || parsed.maxPets <= 0) {
      return false;
    }
    return caps.maxFileSize > 0 && caps.paceFiles > 0 && caps.paceWindow > 0;
  }

  Future<PlanCatalog> publicCatalog() => catalog.readCatalog();
}
