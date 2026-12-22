import 'dart:typed_data';

import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';

class HouseholdFileMeta {
  HouseholdFileMeta({
    required this.householdId,
    required this.mimeType,
    required this.sizeBytes,
    this.petId = '',
  });
  final HouseholdId householdId;
  final MimeType mimeType;
  final int sizeBytes;
  final String petId;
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
  document_id TEXT PRIMARY KEY,
  household_id TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  size_bytes INT NOT NULL,
  pet_id TEXT NOT NULL DEFAULT ''
)
''');
    final petCol = await _conn.execute(
      "SELECT column_name FROM information_schema.columns "
      "WHERE table_name = 'household_file_meta' AND column_name = 'pet_id'",
    );
    if (petCol.isEmpty) {
      await _conn.execute(
        "ALTER TABLE household_file_meta ADD COLUMN pet_id TEXT NOT NULL DEFAULT ''",
      );
    }
    await _conn.execute('''
CREATE TABLE IF NOT EXISTS household_upload_pace (
  user_id TEXT NOT NULL,
  hit_at TIMESTAMPTZ NOT NULL
)
''');
  }

  Future<void> resetForTests() async {
    await _conn.execute('TRUNCATE household_file_meta');
    await _conn.execute('TRUNCATE household_file_keys');
    await _conn.execute('TRUNCATE household_upload_pace');
  }

  Future<int> paceHitsSince({
    required String userId,
    required DateTime since,
  }) async {
    assert(userId.isNotEmpty, 'pre: userId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT COUNT(*) FROM household_upload_pace '
        'WHERE user_id = @u AND hit_at > @since',
      ),
      parameters: {'u': userId, 'since': since.toUtc()},
    );
    final raw = rows.first[0];
    if (raw is int) return raw;
    return int.parse('$raw');
  }

  Future<void> recordPaceHit({
    required String userId,
    required DateTime at,
  }) async {
    assert(userId.isNotEmpty, 'pre: userId');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_upload_pace (user_id, hit_at) VALUES (@u, @t)',
      ),
      parameters: {'u': userId, 't': at.toUtc()},
    );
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
  }

  Future<HouseholdFileMeta?> readMeta(String documentId) async {
    assert(documentId.isNotEmpty, 'pre: documentId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT household_id, mime_type, size_bytes, pet_id FROM household_file_meta '
        'WHERE document_id = @id',
      ),
      parameters: {'id': documentId},
    );
    if (rows.isEmpty) return null;
    return HouseholdFileMeta(
      householdId: HouseholdId(rows.first[0]! as String),
      mimeType: MimeType.fromWire(rows.first[1]! as String),
      sizeBytes: rows.first[2]! as int,
      petId: '${rows.first[3] ?? ''}',
    );
  }

  Future<List<({String documentId, HouseholdFileMeta meta})>> listForHousehold(
    HouseholdId householdId,
  ) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = await _conn.execute(
      Sql.named(
        'SELECT document_id, household_id, mime_type, size_bytes, pet_id '
        'FROM household_file_meta WHERE household_id = @hh',
      ),
      parameters: {'hh': householdId.value},
    );
    return [
      for (final row in rows)
        (
          documentId: row[0]! as String,
          meta: HouseholdFileMeta(
            householdId: HouseholdId(row[1]! as String),
            mimeType: MimeType.fromWire(row[2]! as String),
            sizeBytes: row[3]! as int,
            petId: '${row[4] ?? ''}',
          ),
        ),
    ];
  }

  Future<void> saveMeta({
    required String documentId,
    required HouseholdFileMeta meta,
  }) async {
    assert(documentId.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named(
        'INSERT INTO household_file_meta '
        '(document_id, household_id, mime_type, size_bytes, pet_id) '
        'VALUES (@id, @hh, @mime, @size, @pet) '
        'ON CONFLICT (document_id) DO NOTHING',
      ),
      parameters: {
        'id': documentId,
        'hh': meta.householdId.value,
        'mime': meta.mimeType.name,
        'size': meta.sizeBytes,
        'pet': meta.petId,
      },
    );
  }

  Future<void> deleteMeta(String documentId) async {
    assert(documentId.isNotEmpty, 'pre: documentId');
    await _conn.execute(
      Sql.named('DELETE FROM household_file_meta WHERE document_id = @id'),
      parameters: {'id': documentId},
    );
  }
}
