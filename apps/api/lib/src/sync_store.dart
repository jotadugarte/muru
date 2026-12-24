import 'dart:convert';
import 'dart:io';

import 'package:muru_domain/muru_domain.dart';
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
  household_id TEXT NOT NULL DEFAULT '',
  payload JSONB NOT NULL,
  written_at TIMESTAMPTZ NOT NULL,
  revision BIGINT NOT NULL,
  PRIMARY KEY (entity_type, entity_id, household_id)
)
''');
    await _scopeSyncPrimaryKey();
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

  Future<void> _scopeSyncPrimaryKey() async {
    final col = await _conn.execute(
      "SELECT column_name FROM information_schema.columns "
      "WHERE table_name = 'sync_rows' AND column_name = 'household_id'",
    );
    if (col.isEmpty) {
      await _conn.execute(
        "ALTER TABLE sync_rows ADD COLUMN household_id TEXT NOT NULL DEFAULT ''",
      );
    }
    await _conn.execute('''
UPDATE sync_rows SET household_id = COALESCE(
  NULLIF(payload->>'householdId', ''),
  CASE WHEN entity_type IN ('household', 'household_currency') THEN entity_id ELSE household_id END
)
WHERE household_id = ''
''');
    final pk = await _conn.execute('''
SELECT a.attname
FROM pg_index i
JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
WHERE i.indrelid = 'sync_rows'::regclass AND i.indisprimary
''');
    final cols = [for (final row in pk) '${row[0]}'];
    if (cols.contains('household_id') && cols.length == 3) return;
    await _conn.execute('ALTER TABLE sync_rows DROP CONSTRAINT sync_rows_pkey');
    await _conn.execute(
      'ALTER TABLE sync_rows ADD PRIMARY KEY (entity_type, entity_id, household_id)',
    );
  }

  String _householdIdFor(SyncRow row) {
    final fromPayload = '${row.payload['householdId'] ?? ''}'.trim();
    if (fromPayload.isNotEmpty) return fromPayload;
    if (row.entityType == 'household' || row.entityType == 'household_currency') {
      return row.entityId;
    }
    return '';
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
    const max = 1000;
    final limit = rows.length < max ? rows.length : max;
    assert(limit <= max, 'pre: push batch bound');
    var accepted = 0;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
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
INSERT INTO sync_rows (entity_type, entity_id, household_id, payload, written_at, revision)
VALUES (@t, @id, @hh, @payload::jsonb, @written, @rev)
ON CONFLICT (entity_type, entity_id, household_id) DO UPDATE SET
  payload = EXCLUDED.payload,
  written_at = EXCLUDED.written_at,
  revision = EXCLUDED.revision
WHERE sync_rows.written_at <= EXCLUDED.written_at
RETURNING entity_id
'''),
        parameters: {
          't': row.entityType,
          'id': row.entityId,
          'hh': _householdIdFor(row),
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

  Future<PullResult> pull({
    required int afterRevision,
    HouseholdId? householdId,
  }) async {
    assert(afterRevision >= 0, 'pre: afterRevision');
    final hh = householdId?.value.trim() ?? '';
    final result = await _conn.execute(
      Sql.named(
        hh.isEmpty
            ? 'SELECT entity_type, entity_id, payload, written_at, revision '
                'FROM sync_rows WHERE revision > @r ORDER BY revision ASC LIMIT 1000'
            : 'SELECT entity_type, entity_id, payload, written_at, revision '
                'FROM sync_rows WHERE revision > @r AND household_id = @hh '
                'ORDER BY revision ASC LIMIT 1000',
      ),
      parameters: hh.isEmpty
          ? {'r': afterRevision}
          : {'r': afterRevision, 'hh': hh},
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

  Future<Map<String, Object?>?> petPayload(
    PetId petId, {
    HouseholdId? householdId,
  }) async {
    assert(petId.value.trim().isNotEmpty, 'pre: petId');
    final hh = householdId?.value.trim() ?? '';
    final result = await _conn.execute(
      Sql.named(
        hh.isEmpty
            ? 'SELECT payload FROM sync_rows '
                "WHERE entity_type = 'pet' AND entity_id = @id"
            : 'SELECT payload FROM sync_rows '
                "WHERE entity_type = 'pet' AND entity_id = @id "
                'AND household_id = @hh',
      ),
      parameters: hh.isEmpty
          ? {'id': petId.value}
          : {'id': petId.value, 'hh': hh},
    );
    if (result.isEmpty) return null;
    final payload = result.first[0];
    return payload is Map
        ? Map<String, Object?>.from(payload)
        : Map<String, Object?>.from(jsonDecode(payload as String) as Map);
  }

  Future<String?> documentPetId(
    DocumentId documentId, {
    HouseholdId? householdId,
  }) async {
    assert(documentId.value.trim().isNotEmpty, 'pre: documentId');
    final hh = householdId?.value.trim() ?? '';
    final result = await _conn.execute(
      Sql.named(
        hh.isEmpty
            ? 'SELECT payload FROM sync_rows '
                "WHERE entity_type = 'local_document_meta' AND entity_id = @id"
            : 'SELECT payload FROM sync_rows '
                "WHERE entity_type = 'local_document_meta' AND entity_id = @id "
                'AND household_id = @hh',
      ),
      parameters: hh.isEmpty
          ? {'id': documentId.value}
          : {'id': documentId.value, 'hh': hh},
    );
    if (result.isEmpty) return null;
    final payload = result.first[0];
    final map = payload is Map
        ? Map<String, Object?>.from(payload)
        : Map<String, Object?>.from(jsonDecode(payload as String) as Map);
    final petId = '${map['petId'] ?? ''}'.trim();
    return petId.isEmpty ? null : petId;
  }

  Future<bool> isPetArchived(PetId petId) async {
    final map = await petPayload(petId);
    if (map == null) return false;
    return map['archived'] == true;
  }

  Future<PlanCatalog> catalog() => planCatalog.readCatalog();

  Future<void> close() => _conn.close();
}
