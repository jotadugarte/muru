import 'dart:typed_data';

import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';

class HouseholdFileMeta {
  HouseholdFileMeta({
    required this.householdId,
    required this.mimeType,
    required this.sizeBytes,
    this.petId,
    this.kind = 'petDocument',
  });
  final HouseholdId householdId;
  final MimeType mimeType;
  final StorageBytes sizeBytes;
  final PetId? petId;
  final String kind;
}

PetId? householdFilePetId(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  return PetId(trimmed);
}

/// Postgres metadata and household keys. Bytes stay in the object store.
/// REQ-DOC-005 / REQ-DOC-008
class HouseholdFileMetaStore {
  HouseholdFileMetaStore._(this._conn);
  final Connection _conn;

  static Future<HouseholdFileMetaStore> attach(Connection conn) async {
    final store = HouseholdFileMetaStore._(conn);
    await store._ensureSchema();
    return store;
  }

  Future<void> _ensureSchema() async {
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_file_keys (
  household_id TEXT PRIMARY KEY,
  secret_bytes BYTEA NOT NULL
)
''');
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_file_meta (
  household_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  size_bytes INT NOT NULL,
  pet_id TEXT NOT NULL DEFAULT '',
  kind TEXT NOT NULL DEFAULT 'petDocument',
  PRIMARY KEY (household_id, document_id)
)
''');
    await _scopeMetaPrimaryKey();
    final petCol = await _conn.execute(
      "SELECT column_name FROM information_schema.columns "
      "WHERE table_name = 'household_file_meta' AND column_name = 'pet_id'",
    );
    if (petCol.isEmpty) {
      await _conn.execute(
        "ALTER TABLE household_file_meta ADD COLUMN pet_id TEXT NOT NULL DEFAULT ''",
      );
    }
    final kindCol = await _conn.execute(
      "SELECT column_name FROM information_schema.columns "
      "WHERE table_name = 'household_file_meta' AND column_name = 'kind'",
    );
    if (kindCol.isEmpty) {
      await _conn.execute(
        "ALTER TABLE household_file_meta ADD COLUMN kind TEXT NOT NULL DEFAULT 'petDocument'",
      );
    }
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_upload_pace (
  user_id TEXT NOT NULL,
  hit_at TIMESTAMPTZ NOT NULL
)
''');
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_file_puts (
  household_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  PRIMARY KEY (household_id, document_id)
)
''');
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_file_deletes (
  household_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  PRIMARY KEY (household_id, document_id)
)
''');
  }

  Future<void> _scopeMetaPrimaryKey() async {
    final pk = await _conn.execute('''
SELECT a.attname
FROM pg_index i
JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
WHERE i.indrelid = 'household_file_meta'::regclass AND i.indisprimary
''');
    final cols = [for (final row in pk) '${row[0]}'];
    if (cols.length == 2 &&
        cols.contains('household_id') &&
        cols.contains('document_id')) {
      return;
    }
    await _conn.execute(
      'ALTER TABLE household_file_meta DROP CONSTRAINT household_file_meta_pkey',
    );
    await _conn.execute(
      'ALTER TABLE household_file_meta ADD PRIMARY KEY (household_id, document_id)',
    );
  }

  Future<void> resetForTests() async {
    await _conn.execute('TRUNCATE household_file_meta');
    await _conn.execute('TRUNCATE household_file_keys');
    await _conn.execute('TRUNCATE household_upload_pace');
    await _conn.execute('TRUNCATE household_file_puts');
    await _conn.execute('TRUNCATE household_file_deletes');
  }

  Future<int> paceHitsSince({
    required UserId userId,
    required DateTime since,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT COUNT(*) FROM household_upload_pace '
        'WHERE user_id = @u AND hit_at > @since',
      ),
      parameters: {'u': userId.value, 'since': since.toUtc()},
    );
    final raw = rows.first[0];
    if (raw is int) return raw;
    return int.parse('$raw');
  }

  Future<void> recordPaceHit({
    required UserId userId,
    required DateTime at,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_upload_pace (user_id, hit_at) VALUES (@u, @t)',
      ),
      parameters: {'u': userId.value, 't': at.toUtc()},
    );
    assert(await paceHitsSince(userId: userId, since: DateTime.utc(1970)) > 0,
        'post: pace hit stored');
  }

  Future<bool> claimPaceHit({
    required UserId userId,
    required DateTime at,
    required DateTime since,
    required int maxFiles,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    assert(maxFiles > 0, 'pre: maxFiles');
    final claimed = await _conn.runTx((tx) async {
      await tx.execute(
        Sql.named('SELECT pg_advisory_xact_lock(hashtext(@u))'),
        parameters: {'u': userId.value},
      );
      final rows = await tx.execute(
        Sql.named(
          'SELECT COUNT(*) FROM household_upload_pace '
          'WHERE user_id = @u AND hit_at > @since',
        ),
        parameters: {'u': userId.value, 'since': since.toUtc()},
      );
      final raw = rows.first[0];
      final hits = raw is int ? raw : int.parse('$raw');
      if (hits >= maxFiles) return false;
      await tx.execute(
        Sql.named(
          'INSERT INTO household_upload_pace (user_id, hit_at) VALUES (@u, @t)',
        ),
        parameters: {'u': userId.value, 't': at.toUtc()},
      );
      return true;
    });
    assert(!claimed || await paceHitsSince(userId: userId, since: since) > 0,
        'post: pace claimed');
    return claimed;
  }

  Future<void> releasePaceHit({
    required UserId userId,
    required DateTime hitAt,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    await _conn.runTx((tx) async {
      await tx.execute(
        Sql.named('SELECT pg_advisory_xact_lock(hashtext(@u))'),
        parameters: {'u': userId.value},
      );
      await tx.execute(
        Sql.named(
          'DELETE FROM household_upload_pace '
          'WHERE user_id = @u AND hit_at = @t',
        ),
        parameters: {'u': userId.value, 't': hitAt.toUtc()},
      );
    });
  }

  Future<HouseholdFileKey?> readKey(HouseholdId householdId) async {
    final rows = await _conn.execute(
      Sql.named(
        'SELECT secret_bytes FROM household_file_keys WHERE household_id = @id',
      ),
      parameters: {'id': householdId.value},
    );
    if (rows.isEmpty) return null;
    final raw = rows.first[0];
    final bytes = raw is Uint8List
        ? raw
        : Uint8List.fromList(List<int>.from(raw as List));
    return HouseholdFileKey(householdId: householdId, secretBytes: bytes);
  }

  Future<void> saveKey(HouseholdFileKey key) async {
    assert(key.secretBytes.length == 32, 'pre: key length');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_file_keys (household_id, secret_bytes) '
        'VALUES (@id, @secret) ON CONFLICT (household_id) DO NOTHING',
      ),
      parameters: {
        'id': key.householdId.value,
        'secret': TypedValue(Type.byteArray, Uint8List.fromList(key.secretBytes)),
      },
    );
    assert(await readKey(key.householdId) != null, 'post: key stored');
  }

  Future<HouseholdFileMeta?> readMeta(
    HouseholdId householdId,
    DocumentId documentId,
  ) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT household_id, mime_type, size_bytes, pet_id, kind FROM household_file_meta '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
    if (rows.isEmpty) return null;
    return HouseholdFileMeta(
      householdId: HouseholdId(rows.first[0]! as String),
      mimeType: MimeType.fromWire(rows.first[1]! as String),
      sizeBytes: StorageBytes(rows.first[2]! as int),
      petId: householdFilePetId('${rows.first[3] ?? ''}'),
      kind: '${rows.first[4] ?? 'petDocument'}',
    );
  }

  Future<bool> existsForOtherHousehold(
    HouseholdId householdId,
    DocumentId documentId,
  ) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT 1 FROM household_file_meta '
        'WHERE document_id = @id AND household_id <> @hh LIMIT 1',
      ),
      parameters: {'id': documentId.value, 'hh': householdId.value},
    );
    return rows.isNotEmpty;
  }

  Future<List<({String documentId, HouseholdFileMeta meta})>> listForHousehold(
    HouseholdId householdId,
  ) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT document_id, household_id, mime_type, size_bytes, pet_id, kind '
        'FROM household_file_meta WHERE household_id = @hh',
      ),
      parameters: {'hh': householdId.value},
    );
    final out = <({String documentId, HouseholdFileMeta meta})>[];
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      n++;
      out.add((
        documentId: row[0]! as String,
        meta: HouseholdFileMeta(
          householdId: HouseholdId(row[1]! as String),
          mimeType: MimeType.fromWire(row[2]! as String),
          sizeBytes: StorageBytes(row[3]! as int),
          petId: householdFilePetId('${row[4] ?? ''}'),
          kind: '${row[5] ?? 'petDocument'}',
        ),
      ));
    }
    return out;
  }

  Future<void> saveMeta({
    required DocumentId documentId,
    required HouseholdFileMeta meta,
  }) async {
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await tryInsertMeta(documentId: documentId, meta: meta);
    assert(await readMeta(meta.householdId, documentId) != null, 'post: meta stored');
  }

  Future<bool> tryInsertMeta({
    required DocumentId documentId,
    required HouseholdFileMeta meta,
  }) async {
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'INSERT INTO household_file_meta '
        '(document_id, household_id, mime_type, size_bytes, pet_id, kind) '
        'VALUES (@id, @hh, @mime, @size, @pet, @kind) '
        'ON CONFLICT (household_id, document_id) DO NOTHING '
        'RETURNING document_id',
      ),
      parameters: {
        'id': documentId.value,
        'hh': meta.householdId.value,
        'mime': meta.mimeType.name,
        'size': meta.sizeBytes.value,
        'pet': meta.petId?.value ?? '',
        'kind': meta.kind,
      },
    );
    final inserted = rows.isNotEmpty;
    assert(
      !inserted || await readMeta(meta.householdId, documentId) != null,
      'post: meta inserted',
    );
    return inserted;
  }

  Future<void> deleteMeta(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'DELETE FROM household_file_meta '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
    assert(await readMeta(householdId, documentId) == null, 'post: meta deleted');
  }

  Future<void> markPutting(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_file_puts (household_id, document_id) '
        'VALUES (@hh, @id) ON CONFLICT DO NOTHING',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
  }

  Future<void> clearPutting(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'DELETE FROM household_file_puts '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
  }

  Future<bool> isPutting(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT 1 FROM household_file_puts '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
    return rows.isNotEmpty;
  }

  Future<void> markDeleted(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_file_deletes (household_id, document_id) '
        'VALUES (@hh, @id) ON CONFLICT DO NOTHING',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
  }

  Future<void> clearDeleted(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'DELETE FROM household_file_deletes '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
  }

  Future<bool> isDeleted(HouseholdId householdId, DocumentId documentId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT 1 FROM household_file_deletes '
        'WHERE household_id = @hh AND document_id = @id',
      ),
      parameters: {'hh': householdId.value, 'id': documentId.value},
    );
    return rows.isNotEmpty;
  }
}
