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
    final maxSeats = body['maxSeats'];
    final maxBytes = body['maxLocalDocumentBytes'];
    final maxPets = body['maxPets'];
    final featuresRaw = body['features'];
    if (maxSeats is! int ||
        maxBytes is! int ||
        maxPets is! int ||
        featuresRaw is! Map) {
      return (status: 400, body: {'error': 'invalid_body'});
    }
    if (!PlanCatalogStore.knownTierIds.contains(tierId)) {
      return (status: 400, body: {'error': 'unknown_tier'});
    }
    final current = (await catalog.readCatalog())
        .tiers
        .singleWhere((t) => t.id == tierId);
    final maxFileSize = body['maxFileSizeBytes'] is int
        ? body['maxFileSizeBytes']! as int
        : current.maxFileSizeBytes;
    final paceFiles = body['uploadPaceFiles'] is int
        ? body['uploadPaceFiles']! as int
        : current.uploadPaceFiles;
    final paceWindow = body['uploadPaceWindowMinutes'] is int
        ? body['uploadPaceWindowMinutes']! as int
        : current.uploadPaceWindowMinutes;
    if (maxSeats <= 0 ||
        maxBytes <= 0 ||
        maxPets <= 0 ||
        maxFileSize <= 0 ||
        paceFiles <= 0 ||
        paceWindow <= 0) {
      return (status: 400, body: {'error': 'limits_must_be_positive'});
    }
    final features = <String, bool>{
      for (final e in featuresRaw.entries) '${e.key}': e.value == true,
    };
    final updated = await catalog.updateTier(
      id: tierId,
      maxSeats: maxSeats,
      maxLocalDocumentBytes: maxBytes,
      maxPets: maxPets,
      maxFileSizeBytes: maxFileSize,
      uploadPaceFiles: paceFiles,
      uploadPaceWindowMinutes: paceWindow,
      features: features,
      updatedBy: session.adminUserId.value,
    );
    return (status: 200, body: updated.toJson());
  }

  Future<PlanCatalog> publicCatalog() => catalog.readCatalog();
}
