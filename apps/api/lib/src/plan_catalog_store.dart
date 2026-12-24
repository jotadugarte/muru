import 'dart:convert';

import 'package:postgres/postgres.dart';

import 'plan_catalog.dart';

/// Postgres-backed mutable plan catalog. REQ-PLAN-002
class PlanCatalogStore {
  PlanCatalogStore._(this._conn);
  final Connection _conn;

  static const knownTierIds = {'free', 'family', 'familyAi', 'familyPlus'};

  static Future<PlanCatalogStore> attach(Connection conn) async {
    final store = PlanCatalogStore._(conn);
    await store._ensureSchema();
    await store.ensureDefaultTiers();
    return store;
  }

  Future<void> _ensureSchema() async {
    await _conn.execute('SELECT pg_advisory_lock(88002)');
    try {
      await _conn.execute('''
CREATE TABLE IF NOT EXISTS plan_tiers (
  id TEXT PRIMARY KEY,
  max_seats INT NOT NULL,
  max_local_document_bytes INT NOT NULL,
  max_pets INT NOT NULL,
  features JSONB NOT NULL,
  updated_by TEXT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
)
''');
      await _conn.execute(
        'ALTER TABLE plan_tiers ADD COLUMN IF NOT EXISTS max_file_size_bytes INT NOT NULL DEFAULT 10485760',
      );
      await _conn.execute(
        'ALTER TABLE plan_tiers ADD COLUMN IF NOT EXISTS upload_pace_files INT NOT NULL DEFAULT 20',
      );
      await _conn.execute(
        'ALTER TABLE plan_tiers ADD COLUMN IF NOT EXISTS upload_pace_window_minutes INT NOT NULL DEFAULT 10',
      );
    } finally {
      await _conn.execute('SELECT pg_advisory_unlock(88002)');
    }
  }

  Future<void> resetForTests() async {
    await _conn.execute('TRUNCATE plan_tiers');
    await ensureDefaultTiers();
  }

  /// Seed any missing O4=B tiers from defaults (idempotent). REQ-PLAN-002
  Future<void> ensureDefaultTiers() async {
    final existing = await _conn.execute('SELECT id FROM plan_tiers');
    final have = <String>{};
    const max = 16;
    var n = 0;
    for (final row in existing) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      have.add(row[0] as String);
    }
    final defaults = PlanCatalogService.defaultCatalog();
    n = 0;
    for (final tier in defaults.tiers) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (!have.contains(tier.id)) {
        await _upsertTier(tier, updatedBy: 'seed');
      }
    }
  }

  Future<PlanCatalog> readCatalog() async {
    final result = await _conn.execute(
      'SELECT id, max_seats, max_local_document_bytes, max_pets, features, '
      'max_file_size_bytes, upload_pace_files, upload_pace_window_minutes '
      'FROM plan_tiers ORDER BY id',
    );
    final tiers = <PlanTierConfig>[];
    const max = 16;
    var n = 0;
    for (final row in result) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final id = row[0] as String;
      if (!knownTierIds.contains(id)) continue;
      final featuresRaw = row[4];
      final features = featuresRaw is Map
          ? Map<String, bool>.from(
              featuresRaw.map((k, v) => MapEntry('$k', v == true)),
            )
          : Map<String, bool>.from(
              (jsonDecode(featuresRaw as String) as Map).map(
                (k, v) => MapEntry('$k', v == true),
              ),
            );
      tiers.add(
        PlanTierConfig(
          id: id,
          maxSeats: row[1] as int,
          maxLocalDocumentBytes: row[2] as int,
          maxPets: row[3] as int,
          maxFileSizeBytes: (row[5] as int?) ?? 10 * 1024 * 1024,
          uploadPaceFiles: (row[6] as int?) ?? 20,
          uploadPaceWindowMinutes: (row[7] as int?) ?? 10,
          features: PlanCatalogService.sanitizeFeatures(features),
        ),
      );
    }
    assert(tiers.length == 4, 'post: four O4=B tiers');
    return PlanCatalog(tiers: tiers);
  }

  Future<PlanTierConfig> updateTier({
    required String id,
    required int maxSeats,
    required int maxLocalDocumentBytes,
    required int maxPets,
    required Map<String, bool> features,
    int maxFileSizeBytes = 10 * 1024 * 1024,
    int uploadPaceFiles = 20,
    int uploadPaceWindowMinutes = 10,
    String? updatedBy,
  }) async {
    if (!knownTierIds.contains(id)) {
      throw ArgumentError('unknown_tier:$id');
    }
    if (maxSeats <= 0 ||
        maxLocalDocumentBytes <= 0 ||
        maxPets <= 0 ||
        maxFileSizeBytes <= 0 ||
        uploadPaceFiles <= 0 ||
        uploadPaceWindowMinutes <= 0) {
      throw ArgumentError('limits_must_be_positive');
    }
    final sanitized = PlanCatalogService.sanitizeFeatures(features);
    final tier = PlanTierConfig(
      id: id,
      maxSeats: maxSeats,
      maxLocalDocumentBytes: maxLocalDocumentBytes,
      maxPets: maxPets,
      maxFileSizeBytes: maxFileSizeBytes,
      uploadPaceFiles: uploadPaceFiles,
      uploadPaceWindowMinutes: uploadPaceWindowMinutes,
      features: sanitized,
    );
    await _upsertTier(tier, updatedBy: updatedBy);
    assert((await readCatalog()).tiers.any((t) => t.id == id), 'post: saved');
    return tier;
  }

  Future<void> _upsertTier(PlanTierConfig tier, {String? updatedBy}) async {
    assert(knownTierIds.contains(tier.id), 'pre: known tier');
    await _conn.execute(
      Sql.named('''
INSERT INTO plan_tiers (
  id, max_seats, max_local_document_bytes, max_pets, features,
  max_file_size_bytes, upload_pace_files, upload_pace_window_minutes,
  updated_by, updated_at
) VALUES (
  @id, @seats, @bytes, @pets, @features::jsonb,
  @fileSize, @paceFiles, @paceWindow, @by, NOW()
)
ON CONFLICT (id) DO UPDATE SET
  max_seats = EXCLUDED.max_seats,
  max_local_document_bytes = EXCLUDED.max_local_document_bytes,
  max_pets = EXCLUDED.max_pets,
  features = EXCLUDED.features,
  max_file_size_bytes = EXCLUDED.max_file_size_bytes,
  upload_pace_files = EXCLUDED.upload_pace_files,
  upload_pace_window_minutes = EXCLUDED.upload_pace_window_minutes,
  updated_by = EXCLUDED.updated_by,
  updated_at = NOW()
'''),
      parameters: {
        'id': tier.id,
        'seats': tier.maxSeats,
        'bytes': tier.maxLocalDocumentBytes,
        'pets': tier.maxPets,
        'features': jsonEncode(tier.features),
        'fileSize': tier.maxFileSizeBytes,
        'paceFiles': tier.uploadPaceFiles,
        'paceWindow': tier.uploadPaceWindowMinutes,
        'by': updatedBy,
      },
    );
  }
}
