import 'dart:async';

import 'package:muru_domain/muru_domain.dart';

class HouseholdFileRejectedException implements Exception {
  HouseholdFileRejectedException(this.error);
  final String error;
}

String householdUploadRejectNotice(
  HouseholdFileRejectedException rejected,
  StorageBytes cap,
) {
  if (rejected.error == 'upload_pace') {
    return 'Wait before uploading more files';
  }
  if (rejected.error == 'file_too_large') {
    const mb = 1024 * 1024;
    if (cap.value >= mb && cap.value % mb == 0) {
      return 'File exceeds ${cap.value ~/ mb} MB';
    }
    return 'File exceeds ${cap.value} bytes';
  }
  if (rejected.error == 'heic_conversion_failed') {
    return 'Could not convert HEIC to JPG';
  }
  if (rejected.error == 'unsupported_type') {
    return 'File type is not allowed';
  }
  return 'Upload rejected';
}

LocalDocKind localDocKindFromWire(String raw) {
  for (final kind in LocalDocKind.values) {
    if (kind.name == raw) return kind;
  }
  return LocalDocKind.petDocument;
}

class HouseholdFileListing {
  HouseholdFileListing({
    required this.id,
    required this.petId,
    required this.mimeType,
    this.kind = LocalDocKind.petDocument,
    StorageBytes? sizeBytes,
  }) : sizeBytes = sizeBytes ?? StorageBytes(1);
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
  final LocalDocKind kind;
  final StorageBytes sizeBytes;
}

abstract class HouseholdFileApi {
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  });
  Future<List<int>> download(DocumentId id);
  Future<void> delete(DocumentId id);
  Future<bool> exists(DocumentId id);
  Future<List<HouseholdFileListing>> list();
}

class FakeHouseholdFileApi implements HouseholdFileApi {
  final Map<String, List<int>> remote = {};
  final Map<String, PetId> remotePets = {};
  final Map<String, MimeType> remoteMimes = {};
  final Map<String, LocalDocKind> remoteKinds = {};
  final List<String> deleted = [];
  final Map<String, int> uploadCount = {};
  bool failNextUpload = false;
  bool rejectNextUpload = false;
  bool failNextDelete = false;
  bool failNextList = false;

  @override
  Future<void> upload({
    required DocumentId id,
    required List<int> bytes,
    required MimeType mimeType,
    PetId? petId,
    LocalDocKind kind = LocalDocKind.petDocument,
    bool retry = false,
  }) async {
    if (retry && deleted.contains(id.value) && !remote.containsKey(id.value)) {
      throw HouseholdFileRejectedException('deleted');
    }
    if (rejectNextUpload) {
      rejectNextUpload = false;
      throw HouseholdFileRejectedException('rejected');
    }
    if (failNextUpload) {
      failNextUpload = false;
      throw StateError('upload_failed');
    }
    if (petId == null || petId.value.trim().isEmpty) {
      throw ArgumentError('petId required');
    }
    if (remote.containsKey(id.value)) return;
    deleted.remove(id.value);
    remote[id.value] = List<int>.from(bytes);
    remotePets[id.value] = petId;
    remoteMimes[id.value] = mimeType;
    remoteKinds[id.value] = kind;
    uploadCount[id.value] = (uploadCount[id.value] ?? 0) + 1;
  }

  @override
  Future<List<int>> download(DocumentId id) async {
    final bytes = remote[id.value];
    if (bytes == null) throw StateError('missing');
    return List<int>.from(bytes);
  }

  @override
  Future<void> delete(DocumentId id) async {
    if (failNextDelete) {
      failNextDelete = false;
      throw StateError('delete_failed');
    }
    remote.remove(id.value);
    remotePets.remove(id.value);
    remoteMimes.remove(id.value);
    remoteKinds.remove(id.value);
    deleted.add(id.value);
  }

  @override
  Future<bool> exists(DocumentId id) async => remote.containsKey(id.value);

  @override
  Future<List<HouseholdFileListing>> list() async {
    if (failNextList) {
      failNextList = false;
      throw StateError('list_failed');
    }
    final out = <HouseholdFileListing>[];
    const max = 100000;
    var n = 0;
    for (final id in remote.keys) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final petId = remotePets[id];
      if (petId == null || petId.value.trim().isEmpty) continue;
      out.add(
        HouseholdFileListing(
          id: DocumentId(id),
          petId: petId,
          mimeType: remoteMimes[id] ?? MimeType.pdf,
          kind: remoteKinds[id] ?? LocalDocKind.petDocument,
          sizeBytes: StorageBytes(remote[id]?.length ?? 1),
        ),
      );
    }
    return out;
  }
}

class _PendingUpload {
  _PendingUpload({
    required this.id,
    required this.petId,
    required this.mimeType,
    required this.bytes,
    required this.kind,
  });
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
  final List<int> bytes;
  final LocalDocKind kind;
}

/// Phone cache, offline queue, leftover upload. REQ-DOC-005
class HouseholdFileMobileClient {
  HouseholdFileMobileClient({
    required this.api,
    required this.store,
    required this.upload,
  });

  final HouseholdFileApi api;
  final LocalDocumentStore store;
  final HouseholdDocumentUpload upload;
  bool online = true;
  String? warning;
  final Map<String, List<int>> _local = {};
  final List<_PendingUpload> _pendingUploads = [];
  final List<String> pendingDeletes = [];
  final List<String> finishedDeletes = [];
  final Map<String, LocalDocument> _heldDeletes = {};
  final Map<String, List<int>> _heldDeleteBytes = {};
  final Set<String> _knownRemote = {};
  bool _listRefreshOk = false;
  final Map<String, Completer<void>> _inflightUploads = {};
  final Set<String> _deleting = {};
  static const int _maxPending = 10000;

  /// A lab PDF is gone only after a successful list omitted it. REQ-SAL-005
  bool fileConfirmedGone(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    if (!_listRefreshOk) return false;
    if (pendingUploads.contains(id.value)) return false;
    return !_knownRemote.contains(id.value);
  }

  List<String> get pendingUploads {
    final out = <String>[];
    const max = _maxPending;
    var n = 0;
    for (final p in _pendingUploads) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(p.id.value);
    }
    return out;
  }

  List<int>? localBytes(DocumentId id) => _local[id.value];

  void rememberLocalBytes(DocumentId id, List<int> bytes) {
    _local[id.value] = List<int>.from(bytes);
  }

  Future<void> openRemote({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required LocalDocKind kind,
  }) async {
    assert(id.value.isNotEmpty, 'pre: id');
    if (_deleting.contains(id.value)) return;
    final bytes = await api.download(id);
    if (_deleting.contains(id.value)) return;
    rememberLocalBytes(id, bytes);
    final storedMime =
        mimeType == MimeType.heic ? MimeType.jpeg : mimeType;
    store.rememberStored(
      LocalDocument(
        id: id,
        petId: petId,
        mimeType: storedMime,
        path: FilePath('/cache/${id.value}'),
        size: StorageBytes(bytes.length),
        kind: kind,
      ),
    );
    assert(_deleting.contains(id.value) || localBytes(id) != null, 'post: opened');
  }

  Future<void> add({
    required DocumentId id,
    required PetId petId,
    MimeType? mimeType,
    String? mimeTypeWire,
    required List<int> bytes,
    required LocalDocKind kind,
  }) async {
    assert(id.value.isNotEmpty, 'pre: id');
    assert(petId.value.isNotEmpty, 'pre: petId');
    warning = null;
    _deleting.remove(id.value);
    late final MimeType mime;
    try {
      mime = mimeType ?? MimeType.fromWire(mimeTypeWire ?? '');
      final prepared = await upload.prepare(
        id: id,
        petId: petId,
        mimeType: mime,
        bytes: bytes,
        kind: kind,
      );
      store.add(
        LocalDocument(
          id: id,
          petId: petId,
          mimeType: prepared.mimeType,
          path: FilePath('/cache/${id.value}'),
          size: prepared.size,
          kind: kind,
        ),
      );
      rememberLocalBytes(id, prepared.bytes);
      await _uploadOrQueue(
        _PendingUpload(
          id: id,
          petId: petId,
          mimeType: prepared.mimeType,
          bytes: prepared.bytes,
          kind: kind,
        ),
        retry: false,
      );
    } on FileTooLargeException {
      warning = _oversizeNotice(upload.maxFileSizeBytes);
    } on UnsupportedDocumentTypeException {
      warning = 'File type is not allowed';
    } on HeicConversionFailedException {
      await _uploadHeicFallback(id, petId, bytes, kind);
    }
    assert(warning != null || localBytes(id) != null, 'post: add settled');
  }

  Future<void> _uploadHeicFallback(
    DocumentId id,
    PetId petId,
    List<int> bytes,
    LocalDocKind kind,
  ) async {
    rememberLocalBytes(id, bytes);
    store.rememberStored(
      LocalDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.jpeg,
        path: FilePath('/cache/${id.value}'),
        size: StorageBytes(bytes.length),
        kind: kind,
      ),
    );
    final owned = _beginInflightUpload(id);
    try {
      await _uploadOrQueue(
        _PendingUpload(
          id: id,
          petId: petId,
          mimeType: MimeType.heic,
          bytes: bytes,
          kind: kind,
        ),
        retry: false,
      );
      if (pendingUploads.contains(id.value)) {
        warning ??= 'Upload pending; will retry';
        return;
      }
      if (warning != null) return;
      await _hydrateHeicJpeg(id, petId, kind);
    } finally {
      _endInflightUpload(id, owned: owned);
    }
  }

  Future<void> _hydrateHeicJpeg(
    DocumentId id,
    PetId petId,
    LocalDocKind kind,
  ) async {
    if (_deleting.contains(id.value)) return;
    try {
      final jpeg = await api.download(id);
      if (_deleting.contains(id.value)) return;
      rememberLocalBytes(id, jpeg);
      store.rememberStored(
        LocalDocument(
          id: id,
          petId: petId,
          mimeType: MimeType.jpeg,
          path: FilePath('/cache/${id.value}'),
          size: StorageBytes(jpeg.length),
          kind: kind,
        ),
      );
    } catch (_) {
      if (_deleting.contains(id.value)) return;
      warning = 'Could not download file; retry';
    }
  }

  Future<void> delete(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    _dropPendingUpload(id);
    _deleting.add(id.value);
    await _waitInflightUpload(id);
    if (!online) {
      _holdLocalDelete(id);
      warning = 'Delete pending; will retry';
      assert(warning != null, 'post: delete settled');
      return;
    }
    try {
      await api.delete(id);
      store.delete(id);
      _local.remove(id.value);
      _heldDeletes.remove(id.value);
      _heldDeleteBytes.remove(id.value);
      finishedDeletes.add(id.value);
      warning = null;
    } on HouseholdFileRejectedException {
      _deleting.remove(id.value);
      warning = 'Delete rejected';
    } catch (_) {
      _holdLocalDelete(id);
      warning = 'Delete pending; will retry';
    }
    assert(
      localBytes(id) == null || warning != null,
      'post: delete settled',
    );
  }

  void _dropPendingUpload(DocumentId id) {
    _pendingUploads.removeWhere((pending) => pending.id == id);
  }

  void _holdLocalDelete(DocumentId id) {
    final held = _storedDoc(id);
    if (held != null) _heldDeletes[id.value] = held;
    final bytes = _local[id.value];
    if (bytes != null) _heldDeleteBytes[id.value] = List<int>.from(bytes);
    store.delete(id);
    _local.remove(id.value);
    if (!pendingDeletes.contains(id.value) &&
        pendingDeletes.length < _maxPending) {
      pendingDeletes.add(id.value);
    }
  }

  LocalDocument? _storedDoc(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final doc in store.allLocalDocuments()) {
      if (n >= max) break;
      n++;
      if (doc.id == id) return doc;
    }
    return null;
  }

  Future<void> _restoreHeldDelete(DocumentId id) async {
    final held = _heldDeletes.remove(id.value);
    var bytes = _heldDeleteBytes.remove(id.value);
    if (bytes == null) {
      try {
        bytes = await api.download(id);
      } catch (_) {}
    }
    if (held == null || bytes == null) return;
    _deleting.remove(id.value);
    rememberLocalBytes(id, bytes);
    store.rememberStored(held);
  }

  List<DocumentId> takeFinishedDeletes() {
    final out = <DocumentId>[];
    const max = 10000;
    var n = 0;
    for (final id in finishedDeletes) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(DocumentId(id));
    }
    finishedDeletes.clear();
    return out;
  }

  Future<void> refreshListed({bool flushWrites = true}) async {
    if (!online) return;
    if (flushWrites) {
      await flushPending();
      await uploadLeftovers();
    }
    late final List<HouseholdFileListing> rows;
    try {
      rows = await api.list();
    } catch (_) {
      warning = 'Could not load files; retry';
      return;
    }
    final listed = await _applyListedRows(rows);
    _dropUnlisted(listed);
    _knownRemote
      ..clear()
      ..addAll(listed);
    _listRefreshOk = true;
  }

  Future<Set<String>> _applyListedRows(
    List<HouseholdFileListing> rows,
  ) async {
    final listed = <String>{};
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      n++;
      listed.add(row.id.value);
      await _applyListedRow(row);
    }
    return listed;
  }

  Future<void> _applyListedRow(HouseholdFileListing row) async {
    if (pendingDeletes.contains(row.id.value)) return;
    if (_deleting.contains(row.id.value)) return;
    if (_stored(row.id)) {
      final cached = _local[row.id.value];
      if (cached != null && _looksLikeHeic(cached)) {
        await _hydrateHeicJpeg(row.id, row.petId, row.kind);
      }
      return;
    }
    try {
      await openRemote(
        id: row.id,
        petId: row.petId,
        mimeType: row.mimeType,
        kind: row.kind,
      );
    } catch (_) {
      warning = 'Some household files could not be downloaded';
    }
  }

  bool _stored(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final doc in store.allLocalDocuments()) {
      if (n >= max) break;
      n++;
      if (doc.id == id) return true;
    }
    return false;
  }

  void _dropUnlisted(Set<String> listed) {
    final pending = <String>{};
    const pendingMax = _maxPending;
    var pendingN = 0;
    for (final id in pendingUploads) {
      if (pendingN >= pendingMax) break;
      pendingN++;
      pending.add(id);
    }
    final docs = store.allLocalDocuments();
    const max = 100000;
    var n = 0;
    for (final doc in docs) {
      if (n >= max) break;
      n++;
      if (_deleting.contains(doc.id.value)) {
        store.delete(doc.id);
        _local.remove(doc.id.value);
        continue;
      }
      if (listed.contains(doc.id.value)) continue;
      if (pending.contains(doc.id.value)) continue;
      if (!_knownRemote.contains(doc.id.value)) continue;
      store.delete(doc.id);
      _local.remove(doc.id.value);
    }
  }

  String _oversizeNotice(StorageBytes cap) {
    const mb = 1024 * 1024;
    if (cap.value >= mb && cap.value % mb == 0) {
      return 'File exceeds ${cap.value ~/ mb} MB';
    }
    return 'File exceeds ${cap.value} bytes';
  }

  Future<void> flushPending() async {
    if (!online) return;
    await _flushUploads();
    await _flushDeletes();
  }

  Future<void> uploadLeftovers() async {
    if (!online) return;
    const max = 100000;
    var n = 0;
    for (final doc in store.allLocalDocuments()) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      await _uploadLeftoverDoc(doc);
    }
  }

  Future<void> _uploadLeftoverDoc(LocalDocument doc) async {
    if (_deleting.contains(doc.id.value)) return;
    if (_knownRemote.contains(doc.id.value)) return;
    final present = await _uploadLanded(doc.id);
    if (present != false) return;
    final bytes = _local[doc.id.value];
    if (bytes == null) return;
    final mime = _looksLikeHeic(bytes) ? MimeType.heic : doc.mimeType;
    try {
      await api.upload(
        id: doc.id,
        bytes: bytes,
        mimeType: mime,
        petId: doc.petId,
        kind: doc.kind,
        retry: true,
      );
      _knownRemote.add(doc.id.value);
      if (mime == MimeType.heic) {
        await _hydrateHeicJpeg(doc.id, doc.petId, doc.kind);
      }
    } on HouseholdFileRejectedException catch (rejected) {
      warning = householdUploadRejectNotice(
        rejected,
        upload.maxFileSizeBytes,
      );
      if (_dropRejectedUpload(rejected.error)) _dropLocal(doc.id);
    } catch (_) {
      await _queueLeftoverRetry(doc, mime, bytes);
    }
  }

  Future<void> _queueLeftoverRetry(
    LocalDocument doc,
    MimeType mime,
    List<int> bytes,
  ) async {
    if (await _uploadLanded(doc.id) == true) {
      _knownRemote.add(doc.id.value);
      return;
    }
    _queue(
      _PendingUpload(
        id: doc.id,
        petId: doc.petId,
        mimeType: mime,
        bytes: bytes,
        kind: doc.kind,
      ),
    );
    warning = 'Upload pending; will retry';
  }

  Future<void> _uploadOrQueue(
    _PendingUpload pending, {
    required bool retry,
  }) async {
    if (_deleting.contains(pending.id.value)) return;
    if (!online) {
      _queue(pending);
      return;
    }
    final owned = _beginInflightUpload(pending.id);
    try {
      await api.upload(
        id: pending.id,
        bytes: pending.bytes,
        mimeType: pending.mimeType,
        petId: pending.petId,
        kind: pending.kind,
        retry: retry,
      );
      await _settleStoredUpload(pending);
    } on HouseholdFileRejectedException catch (rejected) {
      _rejectUpload(pending, rejected);
    } catch (_) {
      await _recoverFailedUpload(pending);
    } finally {
      _endInflightUpload(pending.id, owned: owned);
    }
  }

  Future<void> _settleStoredUpload(_PendingUpload pending) async {
    if (_deleting.contains(pending.id.value)) return;
    _knownRemote.add(pending.id.value);
    if (pending.mimeType == MimeType.heic) {
      await _hydrateHeicJpeg(pending.id, pending.petId, pending.kind);
    }
  }

  void _rejectUpload(
    _PendingUpload pending,
    HouseholdFileRejectedException rejected,
  ) {
    warning = householdUploadRejectNotice(
      rejected,
      upload.maxFileSizeBytes,
    );
    if (_dropRejectedUpload(rejected.error)) _dropLocal(pending.id);
  }

  Future<void> _recoverFailedUpload(_PendingUpload pending) async {
    if (_deleting.contains(pending.id.value)) return;
    if (await _uploadLanded(pending.id) == true) {
      await _settleStoredUpload(pending);
      return;
    }
    _queue(pending);
    warning = 'Upload pending; will retry';
  }

  bool _beginInflightUpload(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    if (_inflightUploads.containsKey(id.value)) return false;
    _inflightUploads[id.value] = Completer<void>();
    return true;
  }

  void _endInflightUpload(DocumentId id, {required bool owned}) {
    if (!owned) return;
    final pending = _inflightUploads.remove(id.value);
    if (pending == null || pending.isCompleted) return;
    pending.complete();
  }

  Future<void> _waitInflightUpload(DocumentId id) async {
    final pending = _inflightUploads[id.value];
    if (pending == null) return;
    await pending.future;
  }

  Future<bool?> _uploadLanded(DocumentId id) async {
    try {
      return await api.exists(id);
    } catch (_) {
      return null;
    }
  }

  bool _dropRejectedUpload(String error) {
    return error == 'deleted' ||
        error == 'heic_conversion_failed' ||
        error == 'unsupported_type' ||
        error == 'file_too_large';
  }

  bool _looksLikeHeic(List<int> bytes) {
    if (bytes.length < 12) return false;
    return bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70;
  }

  void _dropLocal(DocumentId id) {
    store.delete(id);
    _local.remove(id.value);
    _dropPendingUpload(id);
  }

  void _queue(_PendingUpload pending) {
    if (_deleting.contains(pending.id.value)) return;
    if (_pendingUploads.length >= _maxPending) return;
    assert(_pendingUploads.length < _maxPending, 'pre: pending bounded');
    _pendingUploads.add(pending);
  }

  Future<void> _flushUploads() async {
    final copy = List<_PendingUpload>.from(_pendingUploads);
    _pendingUploads.clear();
    const max = 10000;
    var n = 0;
    for (final pending in copy) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (_deleting.contains(pending.id.value)) continue;
      final landed = await _uploadLanded(pending.id);
      if (landed == true) {
        _knownRemote.add(pending.id.value);
        if (pending.mimeType == MimeType.heic) {
          await _hydrateHeicJpeg(pending.id, pending.petId, pending.kind);
        }
        continue;
      }
      if (landed == null) {
        _queue(pending);
        continue;
      }
      if (_knownRemote.contains(pending.id.value)) continue;
      await _uploadOrQueue(pending, retry: true);
    }
  }

  Future<void> _flushDeletes() async {
    final copy = List<String>.from(pendingDeletes);
    pendingDeletes.clear();
    const max = 10000;
    var n = 0;
    for (final id in copy) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      try {
        await api.delete(DocumentId(id));
        finishedDeletes.add(id);
        _heldDeletes.remove(id);
        _heldDeleteBytes.remove(id);
      } on HouseholdFileRejectedException {
        await _restoreHeldDelete(DocumentId(id));
        _deleting.remove(id);
        warning = 'Delete rejected';
      } catch (_) {
        pendingDeletes.add(id);
        warning = 'Delete pending; will retry';
      }
    }
  }
}
