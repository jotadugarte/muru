import 'dart:async';

import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _ListedFile {
  _ListedFile({
    required this.id,
    required this.petId,
    required this.mimeType,
    this.kind = LocalDocKind.petDocument,
  });
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
  final LocalDocKind kind;
}

class _Retryable {
  _Retryable({
    required this.kind,
    this.id,
    this.petId,
    this.mimeType,
    this.bytes,
    this.docKind = LocalDocKind.petDocument,
  });
  final String kind;
  final DocumentId? id;
  final PetId? petId;
  final MimeType? mimeType;
  final List<int>? bytes;
  final LocalDocKind docKind;
}

/// Household web files: always download; no durable copy. REQ-WEB-001 / REQ-DOC-005
class HouseholdWebFileClient {
  HouseholdWebFileClient({
    required this.api,
    required this.upload,
    this.documentStore,
  });

  final HouseholdFileApi api;
  final HouseholdDocumentUpload upload;
  final LocalDocumentStore? documentStore;
  bool online = true;
  bool archived = false;
  String? error;
  bool get canRetry => _retry != null || _pendingDeletes.isNotEmpty;
  bool _shouldRetryWrites(bool flushWrites) => flushWrites && canRetry;
  bool get canRetryAdd => _retry?.kind == 'add';
  DocumentId? get retryAddId => canRetryAdd ? _retry?.id : null;
  final List<_ListedFile> _listed = [];
  _Retryable? _retry;
  final List<String> _pendingDeletes = [];
  static const int _maxPendingDeletes = 10000;
  final Map<String, Completer<void>> _inflightUploads = {};
  final Set<String> _deleting = {};
  final Set<String> _listedOnServer = {};
  bool _listRefreshOk = false;
  int _listEpoch = 0;
  static const int _maxListed = 100000;

  /// A lab PDF is gone only after a successful list omitted it. REQ-SAL-005
  bool fileConfirmedGone(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    if (!_listRefreshOk) return false;
    return !_listedOnServer.contains(id.value);
  }

  void rememberListed(
    DocumentId id,
    PetId petId, {
    MimeType mimeType = MimeType.pdf,
    LocalDocKind kind = LocalDocKind.petDocument,
    StorageBytes? sizeBytes,
  }) {
    assert(id.value.isNotEmpty, 'pre: id');
    _listedOnServer.add(id.value);
    if (_listed.length >= _maxListed && !listedIds.contains(id)) return;
    assert(_listed.length <= _maxListed, 'pre: listed bounded');
    final size = sizeBytes ?? StorageBytes(1);
    if (listedIds.contains(id)) {
      _rememberInStore(id, petId, mimeType, kind, size);
      return;
    }
    _listed.add(
      _ListedFile(id: id, petId: petId, mimeType: mimeType, kind: kind),
    );
    _rememberInStore(id, petId, mimeType, kind, size);
    assert(_listed.isNotEmpty, 'post: listed');
  }

  void _rememberInStore(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    LocalDocKind kind,
    StorageBytes sizeBytes,
  ) {
    final store = documentStore;
    if (store == null) return;
    store.delete(id);
    store.rememberStored(
      LocalDocument(
        id: id,
        petId: petId,
        mimeType: mimeType,
        path: FilePath('/listed/${id.value}'),
        size: StorageBytes(sizeBytes.value < 1 ? 1 : sizeBytes.value),
        kind: kind,
      ),
    );
  }

  List<DocumentId> get listedIds {
    final out = <DocumentId>[];
    const max = _maxListed;
    var n = 0;
    for (final row in _listed) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(row.id);
    }
    return out;
  }

  Future<void> refreshListed({bool flushWrites = true}) async {
    if (!online) {
      error = 'List requires internet';
      return;
    }
    if (_shouldRetryWrites(flushWrites)) await retry();
    final epoch = _listEpoch;
    try {
      final rows = await api.list();
      if (epoch != _listEpoch) return;
      _listed.clear();
      _listedOnServer.clear();
      const max = 100000;
      var n = 0;
      for (final row in rows) {
        if (n >= max) break;
        assert(n < max, 'pre: bounded');
        n++;
        if (row.id.value.trim().isEmpty || row.petId.value.trim().isEmpty) {
          continue;
        }
        _listedOnServer.add(row.id.value);
        if (_deleting.contains(row.id.value)) continue;
        rememberListed(
          row.id,
          row.petId,
          mimeType: row.mimeType,
          kind: row.kind,
          sizeBytes: row.sizeBytes,
        );
      }
      _dropUnlistedFromStore();
      _listRefreshOk = true;
      error = null;
    } catch (_) {
      error = 'Could not load files; retry';
    }
  }

  PetId? petOf(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (row.id == id) return row.petId;
    }
    return null;
  }

  LocalDocKind kindOf(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (row.id == id) return row.kind;
    }
    return LocalDocKind.petDocument;
  }

  MimeType mimeOf(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (row.id == id) return row.mimeType;
    }
    return MimeType.pdf;
  }

  List<DocumentId> list(PetId petId) {
    final out = <DocumentId>[];
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (row.petId == petId) out.add(row.id);
    }
    return out;
  }

  bool hasDurableCopy(DocumentId id) => false;

  Future<List<int>?> open(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    if (!online) {
      error = 'Open requires internet';
      return null;
    }
    error = null;
    try {
      final bytes = await api.download(id);
      assert(bytes.isNotEmpty, 'post: downloaded');
      return bytes;
    } catch (_) {
      error = 'Could not open file; retry';
      return null;
    }
  }

  Future<void> add({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    LocalDocKind kind = LocalDocKind.petDocument,
  }) async {
    assert(id.value.isNotEmpty, 'pre: id');
    assert(petId.value.isNotEmpty, 'pre: petId');
    if (canRetry && _retry?.kind == 'add') {
      await retry();
      return;
    }
    _deleting.remove(id.value);
    if (!_allowWrite(id, petId, mimeType, bytes, 'add', docKind: kind)) return;
    await _uploadNow(id, petId, mimeType, bytes, kind, retry: false);
    assert(
      error != null ||
          listedIds.contains(id) ||
          _deleting.contains(id.value),
      'post: added',
    );
  }

  Future<void> replace({
    required DocumentId oldId,
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
  }) async {
    assert(id.value.isNotEmpty, 'pre: id');
    assert(oldId.value.isNotEmpty, 'pre: oldId');
    if (!_allowWrite(id, petId, mimeType, bytes, 'replace')) return;
    await _uploadNow(id, petId, mimeType, bytes, LocalDocKind.petDocument);
    if (error != null) return;
    await api.delete(oldId);
    _forget(oldId);
    assert(!listedIds.contains(oldId), 'post: replaced');
  }

  Future<void> delete(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    if (archived) {
      error = 'Archived pet is view-only';
      return;
    }
    if (!online) {
      error = 'Delete requires internet';
      _queuePendingDelete(id);
      return;
    }
    error = null;
    if (_retry?.id == id) _retry = null;
    _deleting.add(id.value);
    await _waitInflightUpload(id);
    try {
      await api.delete(id);
      _forget(id);
      _deleting.remove(id.value);
      _pendingDeletes.remove(id.value);
      assert(!await api.exists(id), 'post: deleted');
    } on HouseholdFileRejectedException {
      _deleting.remove(id.value);
      error = 'Delete rejected';
      _pendingDeletes.remove(id.value);
    } catch (_) {
      _deleting.remove(id.value);
      error = 'Delete failed; retry';
      _queuePendingDelete(id);
    }
  }

  void _queuePendingDelete(DocumentId id) {
    if (_pendingDeletes.contains(id.value)) return;
    if (_pendingDeletes.length >= _maxPendingDeletes) return;
    _pendingDeletes.add(id.value);
  }

  Future<void> _flushPendingDeletes() async {
    final copy = List<String>.from(_pendingDeletes);
    const max = 10000;
    var n = 0;
    for (final id in copy) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      await delete(DocumentId(id));
    }
  }

  Future<void> retry() async {
    if (_pendingDeletes.isNotEmpty) {
      await _flushPendingDeletes();
    }
    final pending = _retry;
    if (pending == null) return;
    if (!_allowWrite(
      pending.id!,
      pending.petId!,
      pending.mimeType!,
      pending.bytes!,
      'add',
      docKind: pending.docKind,
    )) {
      return;
    }
    await _uploadNow(
      pending.id!,
      pending.petId!,
      pending.mimeType!,
      pending.bytes!,
      pending.docKind,
      retry: true,
    );
  }

  bool _allowWrite(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    String kind, {
    LocalDocKind docKind = LocalDocKind.petDocument,
  }) {
    if (archived) {
      error = 'Archived pet is view-only';
      return false;
    }
    if (!online) {
      error = 'Add requires internet';
      _retry = _Retryable(
        kind: kind,
        id: id,
        petId: petId,
        mimeType: mimeType,
        bytes: bytes,
        docKind: docKind,
      );
      return false;
    }
    return true;
  }

  Future<void> _uploadNow(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    LocalDocKind kind, {
    bool retry = false,
  }) async {
    if (_deleting.contains(id.value)) return;
    _beginInflightUpload(id);
    try {
      await _uploadPreparedNow(id, petId, mimeType, bytes, kind, retry: retry);
    } finally {
      _endInflightUpload(id);
    }
  }

  Future<void> _uploadPreparedNow(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    LocalDocKind kind, {
    required bool retry,
  }) async {
    try {
      final prepared = await upload.prepare(
        id: id,
        petId: petId,
        mimeType: mimeType,
        bytes: bytes,
        kind: kind,
      );
      await _putPrepared(id, petId, prepared, kind, retry: retry);
    } on FileTooLargeException {
      error = _oversizeNotice(upload.maxFileSizeBytes);
    } on UnsupportedDocumentTypeException {
      error = 'File type is not allowed';
    } on HeicConversionFailedException {
      await _uploadHeicFallback(id, petId, mimeType, bytes, kind, retry: retry);
    } on HouseholdFileRejectedException catch (rejected) {
      error = householdUploadRejectNotice(rejected, upload.maxFileSizeBytes);
      _retry = null;
    } catch (_) {
      if (_deleting.contains(id.value)) return;
      try {
        if (await api.exists(id)) {
          // Stored HEIC is JPEG; the local store rejects HEIC. REQ-DOC-006
          final storedMime =
              mimeType == MimeType.heic ? MimeType.jpeg : mimeType;
          rememberListed(
            id,
            petId,
            mimeType: storedMime,
            kind: kind,
            sizeBytes: mimeType == MimeType.heic
                ? await _storedJpegSize(id, bytes)
                : StorageBytes(bytes.isEmpty ? 1 : bytes.length),
          );
          error = null;
          _retry = null;
          return;
        }
      } catch (_) {}
      _queueUploadRetry(id, petId, mimeType, bytes, kind);
    }
  }

  Future<void> _putPrepared(
    DocumentId id,
    PetId petId,
    PreparedHouseholdFile prepared,
    LocalDocKind kind, {
    bool retry = false,
  }) async {
    await api.upload(
      id: id,
      bytes: prepared.bytes,
      mimeType: prepared.mimeType,
      petId: petId,
      kind: kind,
      retry: retry,
    );
    if (_deleting.contains(id.value)) return;
    rememberListed(
      id,
      petId,
      mimeType: prepared.mimeType,
      kind: kind,
      sizeBytes: StorageBytes(prepared.bytes.length),
    );
    error = null;
    _retry = null;
    assert(await api.exists(id), 'post: uploaded');
  }

  Future<void> _uploadHeicFallback(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    LocalDocKind kind, {
    bool retry = false,
  }) async {
    try {
      await api.upload(
        id: id,
        bytes: bytes,
        mimeType: MimeType.heic,
        petId: petId,
        kind: kind,
        retry: retry,
      );
      if (_deleting.contains(id.value)) return;
      rememberListed(
        id,
        petId,
        mimeType: MimeType.jpeg,
        kind: kind,
        sizeBytes: await _storedJpegSize(id, bytes),
      );
      error = null;
      _retry = null;
    } on HouseholdFileRejectedException catch (rejected) {
      error = householdUploadRejectNotice(rejected, upload.maxFileSizeBytes);
      _retry = null;
    } catch (_) {
      if (_deleting.contains(id.value)) return;
      try {
        if (await api.exists(id)) {
          rememberListed(
            id,
            petId,
            mimeType: MimeType.jpeg,
            kind: kind,
            sizeBytes: await _storedJpegSize(id, bytes),
          );
          error = null;
          _retry = null;
          return;
        }
      } catch (_) {}
      _queueUploadRetry(id, petId, mimeType, bytes, kind);
    }
  }

  void _queueUploadRetry(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    LocalDocKind kind,
  ) {
    if (_deleting.contains(id.value)) return;
    error = 'Upload failed; retry';
    _retry = _Retryable(
      kind: 'add',
      id: id,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      docKind: kind,
    );
  }

  /// Stored HEIC is JPEG; list size is the stored file. REQ-DOC-006
  Future<StorageBytes> _storedJpegSize(
    DocumentId id,
    List<int> fallback,
  ) async {
    assert(id.value.isNotEmpty, 'pre: id');
    try {
      final rows = await api.list();
      const max = 100000;
      var n = 0;
      for (final row in rows) {
        if (n >= max) break;
        assert(n < max, 'pre: bounded');
        n++;
        if (row.id == id && row.sizeBytes.value > 0) {
          return row.sizeBytes;
        }
      }
    } catch (_) {}
    try {
      final stored = await api.download(id);
      if (stored.isNotEmpty) {
        final size = StorageBytes(stored.length);
        assert(size.value > 0, 'post: size');
        return size;
      }
    } catch (_) {}
    final size = StorageBytes(1);
    assert(fallback.isNotEmpty || size.value == 1, 'post: size');
    return size;
  }

  String _oversizeNotice(StorageBytes cap) {
    const mb = 1024 * 1024;
    if (cap.value >= mb && cap.value % mb == 0) {
      return 'File exceeds ${cap.value ~/ mb} MB';
    }
    return 'File exceeds ${cap.value} bytes';
  }

  void _dropUnlistedFromStore() {
    final store = documentStore;
    if (store == null) return;
    final listed = <String>{};
    var listedN = 0;
    for (final row in _listed) {
      if (listedN >= _maxListed) break;
      listedN++;
      listed.add(row.id.value);
    }
    final docs = store.allLocalDocuments();
    const max = 100000;
    var n = 0;
    for (final doc in docs) {
      if (n >= max) break;
      n++;
      if (!listed.contains(doc.id.value)) store.delete(doc.id);
    }
  }

  void _forget(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    _listEpoch++;
    _listed.removeWhere((row) => row.id == id);
    _listedOnServer.remove(id.value);
    documentStore?.delete(id);
    assert(!_listedOnServer.contains(id.value), 'post: forgotten');
  }

  void _beginInflightUpload(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    _inflightUploads[id.value] = Completer<void>();
  }

  void _endInflightUpload(DocumentId id) {
    final pending = _inflightUploads.remove(id.value);
    if (pending == null || pending.isCompleted) return;
    pending.complete();
  }

  Future<void> _waitInflightUpload(DocumentId id) async {
    final pending = _inflightUploads[id.value];
    if (pending == null) return;
    await pending.future;
  }
}
