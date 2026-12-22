import 'dart:io';

import 'package:muru_domain/muru_domain.dart';

import 'household_auth.dart';
import 'plan_catalog.dart';
import 'plan_catalog_store.dart';

class FileObjectStore implements ObjectStorePort {
  FileObjectStore(this.root);
  final Directory root;
  static const int _maxObjects = 100000;
  var _count = 0;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  File _file(ObjectKey key) => File('${root.path}/${key.value}');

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
  });
  final HouseholdId householdId;
  final MimeType mimeType;
  final int sizeBytes;
}

/// Household file upload/download/delete. REQ-DOC-005 / REQ-DOC-008
class HouseholdFileHandlers {
  HouseholdFileHandlers({
    required this.auth,
    required this.catalog,
    required this.objects,
    required this.heicConverter,
    this.paceMaxFiles,
    HouseholdFileCipher? cipher,
  }) : cipher = cipher ?? HouseholdFileCipher();

  final HouseholdAuthMemory auth;
  final PlanCatalogStore catalog;
  final ObjectStorePort objects;
  final HeicConverter heicConverter;
  final int? paceMaxFiles;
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
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    if (archived) {
      return (status: 403, body: {'error': 'archived_pet'}, bytes: null);
    }
    final existing = _meta[documentId];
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
    try {
      _paceFor(session, tier).assertAllowed(
        userId: session.userId,
        now: DateTime.now().toUtc(),
      );
    } on UploadPaceExceededException {
      return (status: 429, body: {'error': 'upload_pace'}, bytes: null);
    }
    late final PreparedHouseholdFile prepared;
    try {
      prepared = await HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(tier.maxFileSizeBytes),
        heicConverter: heicConverter,
      ).prepare(
        id: DocumentId(documentId),
        petId: PetId(petId),
        mimeType: MimeType.fromWire(mimeType),
        bytes: bytes,
        kind: LocalDocKind.petDocument,
      );
    } on FileTooLargeException {
      return (status: 413, body: {'error': 'file_too_large'}, bytes: null);
    } on UnsupportedDocumentTypeException {
      return (status: 415, body: {'error': 'unsupported_type'}, bytes: null);
    } on HeicConversionFailedException {
      return (
        status: 422,
        body: {'error': 'heic_conversion_failed'},
        bytes: null,
      );
    }
    final key = _keyFor(session.householdId);
    final sealed = await cipher.encrypt(key: key, plaintext: prepared.bytes);
    final objectKey = ObjectKey.forDocument(
      householdId: session.householdId,
      documentId: prepared.id,
    );
    await objects.put(objectKey, sealed);
    assert(_meta.length < _maxMeta, 'pre: meta bounded');
    _meta[documentId] = _FileMeta(
      householdId: session.householdId,
      mimeType: prepared.mimeType,
      sizeBytes: prepared.size.value,
    );
    _paceFor(session, tier).record(
      userId: session.userId,
      now: DateTime.now().toUtc(),
    );
    return (
      status: 200,
      body: {'ok': true, 'mimeType': prepared.mimeType.name},
      bytes: null,
    );
  }

  Future<({int status, Map<String, Object?> body, List<int>? bytes})> download({
    required String? bearerToken,
    required String documentId,
  }) async {
    final session = await _memberSession(bearerToken);
    if (session == null) {
      return (status: 401, body: {'error': 'unauthorized'}, bytes: null);
    }
    final meta = _meta[documentId];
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
      key: _keyFor(session.householdId),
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
    final meta = _meta[documentId];
    if (meta == null) {
      return (status: 404, body: {'error': 'not_found'});
    }
    if (meta.householdId != session.householdId) {
      return (status: 403, body: {'error': 'forbidden'});
    }
    await objects.delete(
      ObjectKey.forDocument(
        householdId: session.householdId,
        documentId: DocumentId(documentId),
      ),
    );
    _meta.remove(documentId);
    return (status: 200, body: {'ok': true});
  }

  Future<HouseholdSession?> _memberSession(String? bearerToken) async {
    if (bearerToken == null || bearerToken.isEmpty) return null;
    final session = await auth.sessionForToken(bearerToken);
    if (session == null) return null;
    if (!auth.isActiveMember(session)) return null;
    return session;
  }

  HouseholdFileKey _keyFor(HouseholdId householdId) {
    return _keys.putIfAbsent(
      householdId.value,
      () => HouseholdFileKey.generate(householdId),
    );
  }

  Future<PlanTierConfig> _tierFor(HouseholdId householdId) async {
    final catalogData = await catalog.readCatalog();
    return catalogData.tiers.singleWhere((t) => t.id == 'free');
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
