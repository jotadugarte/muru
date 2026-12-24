import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:muru_domain/muru_domain.dart';

import 'household_auth.dart';
import 'household_file_meta_store.dart';
import 'plan_catalog.dart';
import 'plan_catalog_store.dart';
import 'sync_store.dart';

class FileObjectStore implements ObjectStorePort {
  FileObjectStore(this.root);
  final Directory root;
  static const int _maxObjects = 100000;
  static final Map<String, Future<void>> _pathLocks = {};
  var _count = 0;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  File _file(ObjectKey key) {
    final parts = key.value.split('/');
    if (parts.length != 2 ||
        !ObjectKey.isSafeSegment(parts[0]) ||
        !ObjectKey.isSafeSegment(parts[1])) {
      throw ArgumentError('unsafe object key');
    }
    final file = File('${root.path}/${parts[0]}/${parts[1]}');
    final rootPath = root.absolute.path;
    final resolved = file.absolute.path;
    if (resolved != rootPath && !resolved.startsWith('$rootPath/')) {
      throw ArgumentError('object key escaped store');
    }
    return file;
  }

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    assert(ciphertext.isNotEmpty, 'pre: ciphertext');
    assert(_count < _maxObjects, 'pre: store bounded');
    final file = _file(key);
    await file.parent.create(recursive: true);
    await _withExclusiveLock(file, () => _putLocked(file, ciphertext));
    assert(await get(key) != null, 'post: stored');
  }

  Future<void> _putLocked(File file, List<int> ciphertext) async {
    if (await _completeFile(file)) return;
    final putting = File('${file.path}.putting');
    if (await putting.exists()) {
      await _awaitComplete(file);
      if (await _completeFile(file)) return;
    }
    if (await file.exists()) await file.delete();
    await putting.writeAsString('${ciphertext.length}', flush: true);
    try {
      await _writeThenPublish(file, ciphertext);
    } catch (_) {
      await _deleteIfPresent(putting);
      if (await _completeFile(file)) return;
      rethrow;
    }
    await _deleteIfPresent(putting);
    if (!await _completeFile(file)) {
      throw StateError('object put incomplete');
    }
    _count += 1;
  }

  Future<void> _withExclusiveLock(
    File file,
    Future<void> Function() body,
  ) async {
    final path = file.path;
    final previous = _pathLocks[path] ?? Future<void>.value();
    final gate = Completer<void>();
    _pathLocks[path] = gate.future;
    try {
      try {
        await previous;
      } catch (_) {}
      final lockFile = File('$path.lock');
      final raf = await lockFile.open(mode: FileMode.write);
      try {
        await raf.lock(FileLock.exclusive);
        await body();
      } finally {
        try {
          await raf.unlock();
        } catch (_) {}
        await raf.close();
      }
    } finally {
      if (identical(_pathLocks[path], gate.future)) {
        _pathLocks.remove(path);
      }
      if (!gate.isCompleted) gate.complete();
    }
  }

  Future<void> _deleteIfPresent(File file) async {
    if (!await file.exists()) return;
    await file.delete();
    if (await file.exists()) {
      throw FileSystemException('object delete failed', file.path);
    }
  }

  Future<void> _writeThenPublish(File file, List<int> ciphertext) async {
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(ciphertext, flush: true);
    try {
      await file.create(exclusive: true);
    } catch (_) {
      if (await tmp.exists()) await tmp.delete();
      if (await _destFinished(file)) return;
      rethrow;
    }
    await tmp.rename(file.path);
  }

  Future<bool> _destFinished(File file) async {
    if (!await file.exists()) return false;
    return await file.length() > 0;
  }

  Future<bool> _completeFile(File file) async {
    if (!await _destFinished(file)) return false;
    final putting = File('${file.path}.putting');
    if (!await putting.exists()) return true;
    try {
      final expected = int.tryParse((await putting.readAsString()).trim());
      if (expected == null) return false;
      return await file.length() == expected;
    } on FileSystemException {
      return await _destFinished(file) && !await putting.exists();
    }
  }

  Future<void> _awaitComplete(File file) async {
    const max = 250;
    var n = 0;
    while (n < max) {
      if (await _completeFile(file)) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      n++;
    }
  }

  @override
  Future<List<int>?> get(ObjectKey key) async {
    final file = _file(key);
    if (!await _completeFile(file)) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> delete(ObjectKey key) async {
    assert(key.value.isNotEmpty, 'pre: key');
    final file = _file(key);
    await file.parent.create(recursive: true);
    await _withExclusiveLock(file, () async {
      final existed = await _completeFile(file);
      await _deleteIfPresent(file);
      await _deleteIfPresent(File('${file.path}.putting'));
      await _deleteIfPresent(File('${file.path}.tmp'));
      if (existed && _count > 0) _count -= 1;
    });
    assert(await get(key) == null, 'post: deleted');
  }
}

class _FileMeta {
  _FileMeta({
    required this.householdId,
    required this.documentId,
    required this.mimeType,
    required this.sizeBytes,
    required this.petId,
    this.kind = 'petDocument',
  });
  final HouseholdId householdId;
  final String documentId;
  final MimeType mimeType;
  final StorageBytes sizeBytes;
  final PetId? petId;
  final String kind;
}

String _metaKey(HouseholdId householdId, String documentId) =>
    '${householdId.value}\t$documentId';

/// Durable object-store directory. REQ-DOC-005
String objectStoreDirFromEnv(Map<String, String> env) {
  final dir = (env['MURU_OBJECT_STORE_DIR'] ?? '').trim();
  if (dir.isEmpty) {
    throw StateError('MURU_OBJECT_STORE_DIR required');
  }
  return dir;
}

String householdFileKindFromWire(String raw) {
  if (raw == 'health' || raw == 'profilePhoto' || raw == 'petDocument') {
    return raw;
  }
  return 'petDocument';
}

LocalDocKind householdFileKind(String raw) {
  final wire = householdFileKindFromWire(raw);
  for (final kind in LocalDocKind.values) {
    if (kind.name == wire) return kind;
  }
  return LocalDocKind.petDocument;
}

/// Parse POST /household/files JSON. Malformed input is 400, never 500.
({int status, Map<String, Object?> body}) parseHouseholdFileUploadBody(
  String raw,
) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return (status: 400, body: {'error': 'invalid_json'});
    }
    final body = Map<String, dynamic>.from(decoded);
    final b64 = '${body['bytesBase64'] ?? ''}';
    late final List<int> bytes;
    try {
      bytes = b64.isEmpty ? <int>[] : base64Decode(b64);
    } catch (_) {
      return (status: 400, body: {'error': 'invalid_base64'});
    }
    if (bytes.isEmpty) {
      return (status: 400, body: {'error': 'empty_bytes'});
    }
    return (
      status: 200,
      body: {
        'documentId': '${body['documentId'] ?? ''}',
        'petId': '${body['petId'] ?? ''}',
        'mimeType': '${body['mimeType'] ?? ''}',
        'kind': householdFileKindFromWire('${body['kind'] ?? 'petDocument'}'),
        'archived': body['archived'] == true,
        'retry': body['retry'] == true,
        'bytes': bytes,
      },
    );
  } catch (_) {
    return (status: 400, body: {'error': 'invalid_json'});
  }
}

/// Household file upload/download/delete. REQ-DOC-005 / REQ-DOC-008
class HouseholdFileHandlers {
  HouseholdFileHandlers({
    required this.auth,
    required this.catalog,
    required this.objects,
    required this.heicConverter,
    this.paceMaxFiles,
    this.metaStore,
    this.syncStore,
    HouseholdFileCipher? cipher,
  }) : cipher = cipher ?? HouseholdFileCipher();

  final HouseholdAuthMemory auth;
  final PlanCatalogStore catalog;
  final ObjectStorePort objects;
  final HeicConverter heicConverter;
  final int? paceMaxFiles;
  final HouseholdFileMetaStore? metaStore;
  final SyncStore? syncStore;
  final HouseholdFileCipher cipher;
  final Map<String, HouseholdFileKey> _keys = {};
  final Map<String, _FileMeta> _meta = {};
  final Map<String, UploadPaceBook> _pace = {};
  final Set<String> _putting = {};
  final Set<String> _deleted = {};
  static const int _maxMeta = 100000;
  static const int _maxReclaim = 8;

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> upload({
    required String? bearerToken,
    required DocumentId documentId,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    required bool archived,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    assert(petId.value.isNotEmpty, 'pre: petId');
    // Client archived is ignored; synced pet row is the source of truth.
    final _ = archived;
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    final documentKey = documentId.value;
    final petKey = petId.value;
    if (!ObjectKey.isSafeSegment(documentKey) ||
        !ObjectKey.isSafeSegment(petKey)) {
      return (status: 400, body: {'error': 'invalid_id'}, bytes: null);
    }
    if (bytes.isEmpty) {
      return (status: 400, body: {'error': 'empty_bytes'}, bytes: null);
    }
    final petBlock = await _petWriteBlock(petKey, session.householdId);
    if (petBlock != null) {
      return (status: 403, body: {'error': petBlock}, bytes: null);
    }
    final deletedAtStart = await _isDeleted(session.householdId, documentKey);
    if (retry && deletedAtStart) {
      return (status: 409, body: {'error': 'deleted'}, bytes: null);
    }
    final existing = await _readMeta(session.householdId, documentKey);
    if (existing != null) {
      final resumed = await _resumeExisting(session.householdId, documentKey);
      if (resumed != null) return resumed;
    }
    final stored = await _storeNew(
      session: session,
      documentId: documentKey,
      petId: petKey,
      mimeType: mimeType.name,
      bytes: bytes,
      kind: kind.name,
      deletedAtStart: deletedAtStart,
    );
    assert(stored.status > 0, 'post: upload status');
    return stored;
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> _storeNew({
    required HouseholdSession session,
    required String documentId,
    required String petId,
    required String mimeType,
    required List<int> bytes,
    required String kind,
    required bool deletedAtStart,
  }) async {
    final tier = await _tierFor(session.householdId);
    final prepared = await _prepareUpload(
      documentId: documentId,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      tier: tier,
    );
    if (prepared.error != null) return prepared.error!;
    if (!deletedAtStart &&
        await _isDeleted(session.householdId, documentId)) {
      return (status: 409, body: {'error': 'deleted'}, bytes: null);
    }
    try {
      final stored = await _persistPrepared(
        session: session,
        petId: petId,
        prepared: prepared.file!,
        tier: tier,
        kind: kind,
        reclaim: 0,
      );
      if (stored != null) return stored;
      if (await _readMeta(session.householdId, documentId) == null ||
          await _isDeleted(session.householdId, documentId)) {
        return (status: 409, body: {'error': 'deleted'}, bytes: null);
      }
      return (
        status: 200,
        body: {'ok': true, 'mimeType': prepared.file!.mimeType.name},
        bytes: null,
      );
    } finally {
      await _clearPutting(session.householdId, prepared.file!.id);
    }
  }

  Future<void> _clearPutting(HouseholdId householdId, DocumentId id) async {
    _putting.remove(_metaKey(householdId, id.value));
    await metaStore?.clearPutting(householdId, id);
  }

  Future<
      ({
        ({int status, Map<String, Object?> body, List<int>? bytes})? error,
        DateTime? hitAt
      })> _claimPace(
    HouseholdSession session,
    PlanTierConfig tier,
  ) async {
    final now = DateTime.now().toUtc();
    final maxFiles = paceMaxFiles ?? tier.uploadPaceFiles;
    final window = Duration(minutes: tier.uploadPaceWindowMinutes);
    final persisted = metaStore;
    if (persisted != null) {
      final claimed = await persisted.claimPaceHit(
        userId: session.userId,
        at: now,
        since: now.subtract(window),
        maxFiles: maxFiles,
      );
      if (!claimed) {
        return (
          error: (status: 429, body: {'error': 'upload_pace'}, bytes: null),
          hitAt: null,
        );
      }
      return (error: null, hitAt: now);
    }
    final book = _paceFor(session, tier);
    if (!book.allow(userId: session.userId, now: now)) {
      return (
        error: (status: 429, body: {'error': 'upload_pace'}, bytes: null),
        hitAt: null,
      );
    }
    book.record(userId: session.userId, now: now);
    return (error: null, hitAt: now);
  }

  Future<void> _releasePace(
    HouseholdSession session,
    PlanTierConfig tier,
    DateTime hitAt,
  ) async {
    final persisted = metaStore;
    if (persisted != null) {
      await persisted.releasePaceHit(
        userId: session.userId,
        hitAt: hitAt,
      );
      return;
    }
    _paceFor(session, tier).releaseHit(userId: session.userId, hitAt: hitAt);
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})>
      _deletedAfterPace(
    HouseholdSession session,
    PlanTierConfig tier,
    DateTime? claimedAt,
  ) async {
    if (claimedAt != null) await _releasePace(session, tier, claimedAt);
    return (status: 409, body: {'error': 'deleted'}, bytes: null);
  }

  Future<
      ({
        PreparedHouseholdFile? file,
        ({int status, Map<String, Object?> body, List<int>? bytes})? error
      })> _prepareUpload({
    required String documentId,
    required String petId,
    required String mimeType,
    required List<int> bytes,
    required PlanTierConfig tier,
  }) async {
    try {
      final mime = MimeType.fromWire(mimeType);
      final file = await HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(tier.maxFileSizeBytes),
        heicConverter: heicConverter,
      ).prepare(
        id: DocumentId(documentId),
        petId: PetId(petId),
        mimeType: mime,
        bytes: bytes,
        kind: LocalDocKind.petDocument,
      );
      return (file: file, error: null);
    } on FileTooLargeException {
      return (
        file: null,
        error: (status: 413, body: {'error': 'file_too_large'}, bytes: null),
      );
    } on UnsupportedDocumentTypeException {
      return (
        file: null,
        error: (status: 415, body: {'error': 'unsupported_type'}, bytes: null),
      );
    } on HeicConversionFailedException {
      return (
        file: null,
        error: (
          status: 422,
          body: {'error': 'heic_conversion_failed'},
          bytes: null,
        ),
      );
    }
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _persistPrepared({
    required HouseholdSession session,
    required String petId,
    required PreparedHouseholdFile prepared,
    required PlanTierConfig tier,
    required String kind,
    required int reclaim,
  }) async {
    final meta = _FileMeta(
      householdId: session.householdId,
      documentId: prepared.id.value,
      mimeType: prepared.mimeType,
      sizeBytes: prepared.size,
      petId: householdFilePetId(petId),
      kind: kind,
    );
    final claimed = await _tryClaimMeta(session.householdId, prepared.id.value, meta);
    if (!claimed) {
      return _finishExistingClaim(
        session: session,
        petId: petId,
        prepared: prepared,
        tier: tier,
        kind: kind,
        reclaim: reclaim,
      );
    }
    return _putClaimed(
      session: session,
      prepared: prepared,
      tier: tier,
    );
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _finishExistingClaim({
    required HouseholdSession session,
    required String petId,
    required PreparedHouseholdFile prepared,
    required PlanTierConfig tier,
    required String kind,
    required int reclaim,
  }) async {
    final existing = await _readMeta(session.householdId, prepared.id.value);
    final resumed = await _resumeExisting(
      session.householdId,
      prepared.id.value,
    );
    if (resumed != null) return resumed;
    if (await _readMeta(session.householdId, prepared.id.value) == null) {
      if (reclaim >= _maxReclaim) {
        return (status: 409, body: {'error': 'deleted'}, bytes: null);
      }
      return _persistPrepared(
        session: session,
        petId: petId,
        prepared: prepared,
        tier: tier,
        kind: kind,
        reclaim: reclaim + 1,
      );
    }
    return _putClaimed(
      session: session,
      prepared: prepared,
      tier: tier,
      alreadyReserved: existing != null,
    );
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _putClaimed({
    required HouseholdSession session,
    required PreparedHouseholdFile prepared,
    required PlanTierConfig tier,
    bool alreadyReserved = false,
  }) async {
    final paced = await _paceForClaim(session, tier, prepared, alreadyReserved);
    if (paced.error != null) return paced.error;
    final claimedAt = paced.hitAt;
    if (await _objectPresent(session.householdId, prepared.id.value)) {
      return null;
    }
    final waited = await _waitIfPutting(session, tier, prepared, claimedAt);
    if (waited != null ||
        await _objectPresent(session.householdId, prepared.id.value)) {
      return waited;
    }
    return _storeClaimedObject(session, tier, prepared, claimedAt);
  }

  Future<
      ({
        ({int status, Map<String, Object?> body, List<int>? bytes})? error,
        DateTime? hitAt
      })> _paceForClaim(
    HouseholdSession session,
    PlanTierConfig tier,
    PreparedHouseholdFile prepared,
    bool alreadyReserved,
  ) async {
    if (alreadyReserved) return (error: null, hitAt: null);
    final paced = await _claimPace(session, tier);
    if (paced.error != null) {
      await _deleteMeta(session.householdId, prepared.id.value);
    }
    return paced;
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _waitIfPutting(
    HouseholdSession session,
    PlanTierConfig tier,
    PreparedHouseholdFile prepared,
    DateTime? claimedAt,
  ) async {
    if (!await _putInFlight(session.householdId, prepared.id.value)) {
      return null;
    }
    final settled = await _awaitInFlightStore(
      session.householdId,
      prepared.id.value,
    );
    if (await _isDeleted(session.householdId, prepared.id.value)) {
      return _deletedAfterPace(session, tier, claimedAt);
    }
    if (settled) return null;
    return null;
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _storeClaimedObject(
    HouseholdSession session,
    PlanTierConfig tier,
    PreparedHouseholdFile prepared,
    DateTime? claimedAt,
  ) async {
    final puttingKey = _metaKey(session.householdId, prepared.id.value);
    _putting.add(puttingKey);
    await metaStore?.markPutting(session.householdId, prepared.id);
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: prepared.id,
    );
    var stored = false;
    try {
      final key = await _keyFor(session.householdId);
      final sealed = await cipher.encrypt(key: key, plaintext: prepared.bytes);
      await objects.put(objectKey, sealed);
      final lost = await _lostClaimAfterPut(session, prepared, objectKey);
      if (lost) return _deletedAfterPace(session, tier, claimedAt);
      stored = true;
    } catch (_) {
      await _deleteMeta(session.householdId, prepared.id.value);
      if (claimedAt != null) await _releasePace(session, tier, claimedAt);
      rethrow;
    } finally {
      if (!stored) await _clearPutting(session.householdId, prepared.id);
    }
    if (await _lostClaimAfterPut(session, prepared, objectKey)) {
      await _clearPutting(session.householdId, prepared.id);
      return _deletedAfterPace(session, tier, claimedAt);
    }
    assert(prepared.id.value.isNotEmpty, 'post: stored');
    return null;
  }

  Future<bool> _lostClaimAfterPut(
    HouseholdSession session,
    PreparedHouseholdFile prepared,
    ObjectKey objectKey,
  ) async {
    if (await _readMeta(session.householdId, prepared.id.value) != null &&
        !await _isDeleted(session.householdId, prepared.id.value)) {
      return false;
    }
    await objects.delete(objectKey);
    return true;
  }

  Future<bool> _objectPresent(HouseholdId householdId, String documentId) async {
    final sealed = await objects.get(
      ObjectKey.forDocument(
        householdId: householdId,
        documentId: DocumentId(documentId),
      ),
    );
    return sealed != null;
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _resumeExisting(HouseholdId householdId, String documentId) async {
    final settled = await _awaitInFlightStore(householdId, documentId);
    if (await _isDeleted(householdId, documentId)) {
      return (status: 409, body: {'error': 'deleted'}, bytes: null);
    }
    if (settled) {
      return (status: 200, body: {'ok': true, 'duplicate': true}, bytes: null);
    }
    return null;
  }

  Future<bool> _awaitInFlightStore(
    HouseholdId householdId,
    String documentId,
  ) async {
    const max = 250;
    var n = 0;
    while (n < max) {
      if (await _putInFlight(householdId, documentId)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        n++;
        continue;
      }
      if (await _isDeleted(householdId, documentId)) return false;
      if (await _objectPresent(householdId, documentId)) return true;
      final meta = await _readMeta(householdId, documentId);
      if (meta == null) return false;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      n++;
    }
    if (await _putInFlight(householdId, documentId)) return false;
    return _objectPresent(householdId, documentId);
  }

  Future<bool> _putInFlight(HouseholdId householdId, String documentId) async {
    if (_putting.contains(_metaKey(householdId, documentId))) return true;
    return await metaStore?.isPutting(householdId, DocumentId(documentId)) ??
        false;
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> download({
    required String? bearerToken,
    required DocumentId documentId,
  }) async {
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    final documentKey = documentId.value;
    if (!ObjectKey.isSafeSegment(documentKey)) {
      return (status: 400, body: {'error': 'invalid_id'}, bytes: null);
    }
    final meta = await _readMeta(session.householdId, documentKey);
    if (meta == null) {
      return (status: 404, body: {'error': 'not_found'}, bytes: null);
    }
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: documentId,
    );
    final sealed = await objects.get(objectKey);
    if (sealed == null) {
      return (status: 404, body: {'error': 'not_found'}, bytes: null);
    }
    late final List<int> plain;
    try {
      plain = await HouseholdFileAccess(cipher: cipher).decryptForMember(
        key: await _keyFor(session.householdId),
        ciphertext: sealed,
        memberHouseholdId: session.householdId,
        signedIn: true,
      );
    } on HouseholdFileDecryptException {
      return (status: 404, body: {'error': 'not_found'}, bytes: null);
    }
    return (
      status: 200,
      body: {'mimeType': meta.mimeType.name},
      bytes: plain,
    );
  }

  Future<({int status, Map<String, Object?> body})> delete({
    required String? bearerToken,
    required DocumentId documentId,
  }) async {
    assert(documentId.value.isNotEmpty, 'pre: documentId');
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    final documentKey = documentId.value;
    if (!ObjectKey.isSafeSegment(documentKey)) {
      return (status: 400, body: {'error': 'invalid_id'});
    }
    final meta = await _readMeta(session.householdId, documentKey);
    if (meta == null) {
      await _markDeleted(session.householdId, documentKey);
      final missingKey = ObjectKey.forDocument(
        householdId: session.householdId,
        documentId: documentId,
      );
      await objects.delete(missingKey);
      if (await objects.get(missingKey) != null) {
        return (status: 500, body: {'error': 'delete_failed'});
      }
      return (status: 404, body: {'error': 'not_found'});
    }
    var petId = meta.petId?.value.trim() ?? '';
    if (petId.isEmpty) {
      petId = (await syncStore?.documentPetId(
            documentId,
            householdId: session.householdId,
          )) ??
          '';
    }
    if (petId.isEmpty) {
      return (status: 403, body: {'error': 'archived_pet'});
    }
    final petBlock = await _petWriteBlock(petId, session.householdId);
    if (petBlock != null) {
      return (status: 403, body: {'error': petBlock});
    }
    await _markDeleted(session.householdId, documentKey);
    if (await _putInFlight(session.householdId, documentKey)) {
      await _awaitInFlightStore(session.householdId, documentKey);
    }
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: documentId,
    );
    await objects.delete(objectKey);
    if (await objects.get(objectKey) != null) {
      return (status: 500, body: {'error': 'delete_failed'});
    }
    await _deleteMeta(session.householdId, documentKey);
    await _markDeleted(session.householdId, documentKey);
    final deleted = (status: 200, body: {'ok': true});
    assert(deleted.status == 200, 'post: deleted');
    return deleted;
  }

  Future<({int status, Map<String, Object?> body})> list({
    required String? bearerToken,
  }) async {
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    final files = await _listMeta(session.householdId);
    return (status: 200, body: {'files': files});
  }

  Future<List<Map<String, Object?>>> _listMeta(HouseholdId householdId) async {
    final persisted = await metaStore?.listForHousehold(householdId);
    if (persisted != null) return _listPersistedMeta(householdId, persisted);
    return _listMemoryMeta(householdId);
  }

  Future<List<Map<String, Object?>>> _listPersistedMeta(
    HouseholdId householdId,
    List<({String documentId, HouseholdFileMeta meta})> persisted,
  ) async {
    final out = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final row in persisted) {
      if (n >= max) break;
      n++;
      final listed = await _listedFile(
        householdId,
        row.documentId,
        row.meta.petId?.value ?? '',
        row.meta.mimeType.name,
        row.meta.kind,
        row.meta.sizeBytes.value,
      );
      if (listed != null) out.add(listed);
    }
    return out;
  }

  Future<List<Map<String, Object?>>> _listMemoryMeta(
    HouseholdId householdId,
  ) async {
    final out = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final entry in _meta.entries) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (entry.value.householdId != householdId) continue;
      final listed = await _listedFile(
        householdId,
        entry.value.documentId,
        entry.value.petId?.value ?? '',
        entry.value.mimeType.name,
        entry.value.kind,
        entry.value.sizeBytes.value,
      );
      if (listed != null) out.add(listed);
    }
    return out;
  }

  Future<Map<String, Object?>?> _listedFile(
    HouseholdId householdId,
    String documentId,
    String storedPetId,
    String mimeType,
    String kind,
    int sizeBytes,
  ) async {
    if (!await _objectPresent(householdId, documentId)) return null;
    final petId = await _listedPetId(householdId, documentId, storedPetId);
    if (petId == null) return null;
    return {
      'documentId': documentId,
      'petId': petId,
      'mimeType': mimeType,
      'kind': kind,
      'sizeBytes': sizeBytes,
    };
  }

  Future<String?> _listedPetId(
    HouseholdId householdId,
    String documentId,
    String stored,
  ) async {
    final petId = stored.trim();
    if (petId.isNotEmpty) return petId;
    return syncStore?.documentPetId(
      DocumentId(documentId),
      householdId: householdId,
    );
  }

  Future<String?> _petWriteBlock(String petId, HouseholdId householdId) async {
    final store = syncStore;
    if (store == null) return 'archived_pet';
    final payload = await store.petPayload(
      PetId(petId),
      householdId: householdId,
    );
    if (payload == null) return 'archived_pet';
    final owner = '${payload['householdId'] ?? ''}'.trim();
    if (owner.isEmpty || owner != householdId.value) return 'forbidden';
    if (payload['archived'] == true) return 'archived_pet';
    return null;
  }

  Future<HouseholdSession?> _memberSession(String? bearerToken) async {
    if (bearerToken == null || bearerToken.isEmpty) return null;
    final session = await auth.sessionForToken(bearerToken);
    if (session == null) return null;
    if (!auth.isActiveMember(session)) return null;
    return session;
  }

  Future<HouseholdFileKey> _keyFor(HouseholdId householdId) async {
    final persisted = await metaStore?.readKey(householdId);
    if (persisted != null) return persisted;
    final cached = _keys[householdId.value];
    if (cached != null) return cached;
    final created = HouseholdFileKey.generate(householdId);
    await metaStore?.saveKey(created);
    final stored = await metaStore?.readKey(householdId);
    final key = stored ?? created;
    _keys[householdId.value] = key;
    assert(key.secretBytes.length == 32, 'post: key stored');
    return key;
  }

  Future<_FileMeta?> _readMeta(HouseholdId householdId, String documentId) async {
    final persisted =
        await metaStore?.readMeta(householdId, DocumentId(documentId));
    if (persisted != null) {
      return _FileMeta(
        householdId: persisted.householdId,
        documentId: documentId,
        mimeType: persisted.mimeType,
        sizeBytes: persisted.sizeBytes,
        petId: persisted.petId,
        kind: persisted.kind,
      );
    }
    return _meta[_metaKey(householdId, documentId)];
  }

  Future<bool> _tryClaimMeta(
    HouseholdId householdId,
    String documentId,
    _FileMeta meta,
  ) async {
    assert(_meta.length < _maxMeta, 'pre: meta bounded');
    final persisted = metaStore;
    if (persisted != null) {
      final inserted = await persisted.tryInsertMeta(
        documentId: DocumentId(documentId),
        meta: HouseholdFileMeta(
          householdId: meta.householdId,
          mimeType: meta.mimeType,
          sizeBytes: meta.sizeBytes,
          petId: meta.petId,
          kind: meta.kind,
        ),
      );
      if (!inserted) return false;
      _meta[_metaKey(householdId, documentId)] = meta;
      await _clearDeleted(householdId, documentId);
      return true;
    }
    final key = _metaKey(householdId, documentId);
    if (_meta.containsKey(key)) return false;
    _meta[key] = meta;
    await _clearDeleted(householdId, documentId);
    return true;
  }

  Future<void> _deleteMeta(HouseholdId householdId, String documentId) async {
    _meta.remove(_metaKey(householdId, documentId));
    await metaStore?.deleteMeta(householdId, DocumentId(documentId));
  }

  Future<bool> _isDeleted(HouseholdId householdId, String documentId) async {
    if (_deleted.contains(_metaKey(householdId, documentId))) return true;
    return await metaStore?.isDeleted(householdId, DocumentId(documentId)) ??
        false;
  }

  Future<void> _markDeleted(HouseholdId householdId, String documentId) async {
    _deleted.add(_metaKey(householdId, documentId));
    await metaStore?.markDeleted(householdId, DocumentId(documentId));
  }

  Future<void> _clearDeleted(HouseholdId householdId, String documentId) async {
    _deleted.remove(_metaKey(householdId, documentId));
    await metaStore?.clearDeleted(householdId, DocumentId(documentId));
  }

  Future<PlanTierConfig> _tierFor(HouseholdId householdId) async {
    final catalogData = await catalog.readCatalog();
    final tierId = auth.planTierFor(householdId).name;
    return catalogData.tiers.singleWhere((t) => t.id == tierId);
  }

  UploadPaceBook _paceFor(HouseholdSession session, PlanTierConfig tier) {
    final maxFiles = paceMaxFiles ?? tier.uploadPaceFiles;
    return _pace.putIfAbsent(
      session.householdId.value,
      () => UploadPaceBook(
        maxFiles: maxFiles,
        window: Duration(minutes: tier.uploadPaceWindowMinutes),
      ),
    );
  }
}
