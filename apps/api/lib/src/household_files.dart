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
    await file.writeAsBytes(ciphertext, flush: true);
    _count += 1;
  }

  @override
  Future<List<int>?> get(ObjectKey key) async {
    final file = _file(key);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> delete(ObjectKey key) async {
    final file = _file(key);
    if (await file.exists()) await file.delete();
  }
}

class _FileMeta {
  _FileMeta({
    required this.householdId,
    required this.mimeType,
    required this.sizeBytes,
    required this.petId,
  });
  final HouseholdId householdId;
  final MimeType mimeType;
  final int sizeBytes;
  final String petId;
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
  static const int _maxMeta = 100000;

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> upload({
    required String? bearerToken,
    required String documentId,
    required String petId,
    required String mimeType,
    required List<int> bytes,
    required bool archived,
  }) async {
    // Client archived is ignored; synced pet row is the source of truth.
    final _ = archived;
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    if (documentId.trim().isEmpty ||
        petId.trim().isEmpty ||
        !ObjectKey.isSafeSegment(documentId) ||
        !ObjectKey.isSafeSegment(petId)) {
      return (status: 400, body: {'error': 'invalid_id'}, bytes: null);
    }
    if (bytes.isEmpty) {
      return (status: 400, body: {'error': 'empty_bytes'}, bytes: null);
    }
    final petBlock = await _petWriteBlock(petId, session.householdId);
    if (petBlock != null) {
      return (status: 403, body: {'error': petBlock}, bytes: null);
    }
    final existing = await _readMeta(documentId);
    if (existing != null) {
      if (existing.householdId != session.householdId) {
        return (status: 403, body: {'error': 'forbidden'}, bytes: null);
      }
      return (status: 200, body: {'ok': true, 'duplicate': true}, bytes: null);
    }
    return _storeNew(
      session: session,
      documentId: documentId,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
    );
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> _storeNew({
    required HouseholdSession session,
    required String documentId,
    required String petId,
    required String mimeType,
    required List<int> bytes,
  }) async {
    final tier = await _tierFor(session.householdId);
    final paced = await _paceBlock(session, tier);
    if (paced != null) return paced;
    final prepared = await _prepareUpload(
      documentId: documentId,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      tier: tier,
    );
    if (prepared.error != null) return prepared.error!;
    await _persistPrepared(
      session: session,
      petId: petId,
      prepared: prepared.file!,
      tier: tier,
    );
    return (
      status: 200,
      body: {'ok': true, 'mimeType': prepared.file!.mimeType.name},
      bytes: null,
    );
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})?>
      _paceBlock(
    HouseholdSession session,
    PlanTierConfig tier,
  ) async {
    final now = DateTime.now().toUtc();
    final maxFiles = paceMaxFiles ?? tier.uploadPaceFiles;
    final window = Duration(minutes: tier.uploadPaceWindowMinutes);
    final persisted = metaStore;
    if (persisted != null) {
      final hits = await persisted.paceHitsSince(
        userId: session.userId.value,
        since: now.subtract(window),
      );
      if (hits >= maxFiles) {
        return (status: 429, body: {'error': 'upload_pace'}, bytes: null);
      }
      return null;
    }
    try {
      _paceFor(session, tier).assertAllowed(
        userId: session.userId,
        now: now,
      );
      return null;
    } on UploadPaceExceededException {
      return (status: 429, body: {'error': 'upload_pace'}, bytes: null);
    }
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

  Future<void> _persistPrepared({
    required HouseholdSession session,
    required String petId,
    required PreparedHouseholdFile prepared,
    required PlanTierConfig tier,
  }) async {
    final key = await _keyFor(session.householdId);
    final sealed = await cipher.encrypt(key: key, plaintext: prepared.bytes);
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: prepared.id,
    );
    await objects.put(objectKey, sealed);
    await _writeMeta(
      prepared.id.value,
      _FileMeta(
        householdId: session.householdId,
        mimeType: prepared.mimeType,
        sizeBytes: prepared.size.value,
        petId: petId,
      ),
    );
    final now = DateTime.now().toUtc();
    final persisted = metaStore;
    if (persisted != null) {
      await persisted.recordPaceHit(userId: session.userId.value, at: now);
    } else {
      _paceFor(session, tier).record(userId: session.userId, now: now);
    }
    assert(prepared.id.value.isNotEmpty, 'post: stored');
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> download({
    required String? bearerToken,
    required String documentId,
  }) async {
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    if (documentId.trim().isEmpty || !ObjectKey.isSafeSegment(documentId)) {
      return (status: 400, body: {'error': 'invalid_id'}, bytes: null);
    }
    final meta = await _readMeta(documentId);
    if (meta == null) {
      return (status: 404, body: {'error': 'not_found'}, bytes: null);
    }
    if (meta.householdId != session.householdId) {
      return (status: 403, body: {'error': 'forbidden'}, bytes: null);
    }
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: DocumentId(documentId),
    );
    final sealed = await objects.get(objectKey);
    if (sealed == null) {
      return (status: 404, body: {'error': 'not_found'}, bytes: null);
    }
    final plain = await HouseholdFileAccess(cipher: cipher).decryptForMember(
      key: await _keyFor(session.householdId),
      ciphertext: sealed,
      memberHouseholdId: session.householdId,
      signedIn: true,
    );
    return (
      status: 200,
      body: {'mimeType': meta.mimeType.name},
      bytes: plain,
    );
  }

  Future<({int status, Map<String, Object?> body})> delete({
    required String? bearerToken,
    required String documentId,
  }) async {
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'});
    }
    if (documentId.trim().isEmpty || !ObjectKey.isSafeSegment(documentId)) {
      return (status: 400, body: {'error': 'invalid_id'});
    }
    final meta = await _readMeta(documentId);
    if (meta == null) {
      return (status: 404, body: {'error': 'not_found'});
    }
    if (meta.householdId != session.householdId) {
      return (status: 403, body: {'error': 'forbidden'});
    }
    var petId = meta.petId.trim();
    if (petId.isEmpty) {
      petId = (await syncStore?.documentPetId(documentId)) ?? '';
    }
    if (petId.isEmpty) {
      return (status: 403, body: {'error': 'archived_pet'});
    }
    final petBlock = await _petWriteBlock(petId, session.householdId);
    if (petBlock != null) {
      return (status: 403, body: {'error': petBlock});
    }
    await objects.delete(
      ObjectKey.forDocument(
        householdId: session.householdId,
        documentId: DocumentId(documentId),
      ),
    );
    await _deleteMeta(documentId);
    return (status: 200, body: {'ok': true});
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
    if (persisted != null) {
      final out = <Map<String, Object?>>[];
      const max = 100000;
      var n = 0;
      for (final row in persisted) {
        if (n >= max) break;
        n++;
        final petId = await _listedPetId(row.documentId, row.meta.petId);
        if (petId == null) continue;
        out.add({
          'documentId': row.documentId,
          'petId': petId,
          'mimeType': row.meta.mimeType.name,
        });
      }
      return out;
    }
    final out = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final entry in _meta.entries) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (entry.value.householdId != householdId) continue;
      final petId = await _listedPetId(entry.key, entry.value.petId);
      if (petId == null) continue;
      out.add({
        'documentId': entry.key,
        'petId': petId,
        'mimeType': entry.value.mimeType.name,
      });
    }
    return out;
  }

  Future<String?> _listedPetId(String documentId, String stored) async {
    final petId = stored.trim();
    if (petId.isNotEmpty) return petId;
    return syncStore?.documentPetId(documentId);
  }

  Future<String?> _petWriteBlock(String petId, HouseholdId householdId) async {
    final store = syncStore;
    if (store == null) return 'archived_pet';
    final payload = await store.petPayload(petId);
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

  Future<_FileMeta?> _readMeta(String documentId) async {
    final persisted = await metaStore?.readMeta(documentId);
    if (persisted != null) {
      return _FileMeta(
        householdId: persisted.householdId,
        mimeType: persisted.mimeType,
        sizeBytes: persisted.sizeBytes,
        petId: persisted.petId,
      );
    }
    return _meta[documentId];
  }

  Future<void> _writeMeta(String documentId, _FileMeta meta) async {
    assert(_meta.length < _maxMeta, 'pre: meta bounded');
    _meta[documentId] = meta;
    await metaStore?.saveMeta(
      documentId: documentId,
      meta: HouseholdFileMeta(
        householdId: meta.householdId,
        mimeType: meta.mimeType,
        sizeBytes: meta.sizeBytes,
        petId: meta.petId,
      ),
    );
  }

  Future<void> _deleteMeta(String documentId) async {
    _meta.remove(documentId);
    await metaStore?.deleteMeta(documentId);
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
