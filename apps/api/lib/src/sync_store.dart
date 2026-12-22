import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';

import 'admin_auth.dart';
import 'household_file_meta_store.dart';
import 'plan_catalog.dart';
import 'plan_catalog_store.dart';

class SyncRow {
  SyncRow({
    required this.entityType,
    required this.entityId,
    required this.payload,
    required this.writtenAt,
    required this.revision,
  });

  final String entityType;
  final String entityId;
  final Map<String, Object?> payload;
  final DateTime writtenAt;
  final int revision;

  Map<String, Object?> toJson() => {
        'entityType': entityType,
        'entityId': entityId,
        'payload': payload,
        'writtenAt': writtenAt.toIso8601String(),
        'revision': revision,
      };

  factory SyncRow.fromJson(Map<String, Object?> json) {
    return SyncRow(
      entityType: json['entityType']! as String,
      entityId: json['entityId']! as String,
      payload: Map<String, Object?>.from(json['payload']! as Map),
      writtenAt: DateTime.parse(json['writtenAt']! as String),
      revision: json['revision']! as int,
    );
  }
}

class PushResult {
  PushResult({required this.accepted});
  final int accepted;
}

class PullResult {
  PullResult({required this.rows, required this.serverRevision});
  final List<SyncRow> rows;
  final int serverRevision;
}

/// PostgreSQL revision store with LWW per row. REQ-SYNC-001
class SyncStore {
  SyncStore._(this._conn);
  final Connection _conn;
  int _revisionSeq = 0;
  late final PlanCatalogStore planCatalog;
  late final AdminAuthStore adminAuth;
  late final HouseholdFileMetaStore householdFiles;

  static Future<SyncStore> connect({
    required String endpoint,
    required int port,
    required String database,
    required String username,
    required String password,
    SslMode sslMode = SslMode.require,
  }) async {
    final conn = await Connection.open(
      Endpoint(
        host: endpoint,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: ConnectionSettings(sslMode: sslMode),
    );
    final store = SyncStore._(conn);
    await store._ensureSchema();
    store.planCatalog = await PlanCatalogStore.attach(conn);
    store.adminAuth = await AdminAuthStore.attach(conn);
    store.householdFiles = await HouseholdFileMetaStore.attach(conn);
    // RISK-BOOTSTRAP / REQ-ADMIN-001 — never fail attach if seed fails.
    try {
      await store.adminAuth.bootstrapFromEnv(
        email: Platform.environment['MURU_ADMIN_BOOTSTRAP_EMAIL'],
        password: Platform.environment['MURU_ADMIN_BOOTSTRAP_PASSWORD'],
      );
    } catch (_) {
      // Public catalog / sync must still come up without a first admin.
    }
    return store;
  }

  String health() => 'ok';

  Future<void> _ensureSchema() async {
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS sync_rows (
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  payload JSONB NOT NULL,
  written_at TIMESTAMPTZ NOT NULL,
  revision BIGINT NOT NULL,
  PRIMARY KEY (entity_type, entity_id)
)
''');
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS sync_meta (
  id INT PRIMARY KEY,
  revision_seq BIGINT NOT NULL
)
''');
    await _conn.execute('''
INSERT INTO sync_meta (id, revision_seq) VALUES (1, 0)
ON CONFLICT (id) DO NOTHING
''');
    final r = await _conn.execute('SELECT revision_seq FROM sync_meta WHERE id = 1');
    _revisionSeq = r.first[0] as int;
  }

  Future<void> resetForTests() async {
    await _conn.execute('TRUNCATE sync_rows');
    await _conn.execute('UPDATE sync_meta SET revision_seq = 0 WHERE id = 1');
    _revisionSeq = 0;
    await adminAuth.resetForTests();
    await planCatalog.resetForTests();
    await householdFiles.resetForTests();
  }

  Future<List<List<Object?>>> debugQuery(String sql) async {
    final rows = await _conn.execute(sql);
    return [for (final row in rows) row.toList()];
  }

  Future<PushResult> push({required List<SyncRow> rows}) async {
    assert(rows.length <= 1000, 'pre: push batch bound');
    var accepted = 0;
    for (final row in rows) {
      final revResult = await _conn.execute(
        Sql.named(
          'UPDATE sync_meta SET revision_seq = revision_seq + 1 '
          'WHERE id = 1 RETURNING revision_seq',
        ),
      );
      final rev = revResult.first[0] as int;
      _revisionSeq = rev;
      final result = await _conn.execute(
        Sql.named('''
INSERT INTO sync_rows (entity_type, entity_id, payload, written_at, revision)
VALUES (@t, @id, @payload::jsonb, @written, @rev)
ON CONFLICT (entity_type, entity_id) DO UPDATE SET
  payload = EXCLUDED.payload,
  written_at = EXCLUDED.written_at,
  revision = EXCLUDED.revision
WHERE sync_rows.written_at <= EXCLUDED.written_at
RETURNING entity_id
'''),
        parameters: {
          't': row.entityType,
          'id': row.entityId,
          'payload': jsonEncode(row.payload),
          'written': row.writtenAt.toUtc(),
          'rev': rev,
        },
      );
      if (result.isNotEmpty) {
        accepted += 1;
      }
    }
    assert(accepted <= rows.length, 'post: accepted bound');
    return PushResult(accepted: accepted);
  }

  Future<PullResult> pull({required int afterRevision}) async {
    assert(afterRevision >= 0, 'pre: afterRevision');
    final result = await _conn.execute(
      Sql.named(
        'SELECT entity_type, entity_id, payload, written_at, revision '
        'FROM sync_rows WHERE revision > @r ORDER BY revision ASC LIMIT 1000',
      ),
      parameters: {'r': afterRevision},
    );
    final rows = <SyncRow>[];
    for (final row in result) {
      final payload = row[2];
      final map = payload is Map
          ? Map<String, Object?>.from(payload)
          : Map<String, Object?>.from(jsonDecode(payload as String) as Map);
      rows.add(
        SyncRow(
          entityType: row[0] as String,
          entityId: row[1] as String,
          payload: map,
          writtenAt: (row[3] as DateTime).toUtc(),
          revision: row[4] as int,
        ),
      );
    }
    return PullResult(rows: rows, serverRevision: _revisionSeq);
  }

  Future<Map<String, Object?>?> petPayload(String petId) async {
    assert(petId.trim().isNotEmpty, 'pre: petId');
    final result = await _conn.execute(
      Sql.named(
        'SELECT payload FROM sync_rows '
        "WHERE entity_type = 'pet' AND entity_id = @id",
      ),
      parameters: {'id': petId},
    );
    if (result.isEmpty) return null;
    final payload = result.first[0];
    return payload is Map
        ? Map<String, Object?>.from(payload)
        : Map<String, Object?>.from(jsonDecode(payload as String) as Map);
  }

  Future<String?> documentPetId(String documentId) async {
    assert(documentId.trim().isNotEmpty, 'pre: documentId');
    final result = await _conn.execute(
      Sql.named(
        'SELECT payload FROM sync_rows '
        "WHERE entity_type = 'local_document_meta' AND entity_id = @id",
      ),
      parameters: {'id': documentId},
    );
    if (result.isEmpty) return null;
    final payload = result.first[0];
    final map = payload is Map
        ? Map<String, Object?>.from(payload)
        : Map<String, Object?>.from(jsonDecode(payload as String) as Map);
    final petId = '${map['petId'] ?? ''}'.trim();
    return petId.isEmpty ? null : petId;
  }

  Future<bool> isPetArchived(String petId) async {
    final map = await petPayload(petId);
    if (map == null) return false;
    return map['archived'] == true;
  }

  Future<PlanCatalog> catalog() => planCatalog.readCatalog();

  Future<void> close() => _conn.close();
}
