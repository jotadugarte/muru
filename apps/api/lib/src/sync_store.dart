import 'dart:convert';

import 'package:postgres/postgres.dart';

import 'plan_catalog.dart';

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

  static Future<SyncStore> connect({
    required String endpoint,
    required int port,
    required String database,
    required String username,
    required String password,
  }) async {
    final conn = await Connection.open(
      Endpoint(
        host: endpoint,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
    final store = SyncStore._(conn);
    await store._ensureSchema();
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
  }

  Future<PushResult> push({required List<SyncRow> rows}) async {
    assert(rows.length <= 1000, 'pre: push batch bound');
    var accepted = 0;
    for (final row in rows) {
      final existing = await _conn.execute(
        Sql.named(
          'SELECT written_at, revision FROM sync_rows '
          'WHERE entity_type = @t AND entity_id = @id',
        ),
        parameters: {'t': row.entityType, 'id': row.entityId},
      );
      var apply = true;
      if (existing.isNotEmpty) {
        final existingWritten = existing.first[0] as DateTime;
        if (row.writtenAt.isBefore(existingWritten.toUtc())) {
          apply = false;
        }
      }
      if (!apply) continue;
      _revisionSeq += 1;
      final rev = _revisionSeq;
      await _conn.execute(
        Sql.named('''
INSERT INTO sync_rows (entity_type, entity_id, payload, written_at, revision)
VALUES (@t, @id, @payload::jsonb, @written, @rev)
ON CONFLICT (entity_type, entity_id) DO UPDATE SET
  payload = EXCLUDED.payload,
  written_at = EXCLUDED.written_at,
  revision = EXCLUDED.revision
'''),
        parameters: {
          't': row.entityType,
          'id': row.entityId,
          'payload': jsonEncode(row.payload),
          'written': row.writtenAt.toUtc(),
          'rev': rev,
        },
      );
      accepted += 1;
    }
    await _conn.execute(
      Sql.named('UPDATE sync_meta SET revision_seq = @r WHERE id = 1'),
      parameters: {'r': _revisionSeq},
    );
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

  PlanCatalog catalog() => PlanCatalogService.defaultCatalog();

  Future<void> close() => _conn.close();
}
