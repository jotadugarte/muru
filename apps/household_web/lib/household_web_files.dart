import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _ListedFile {
  _ListedFile({
    required this.id,
    required this.petId,
    required this.mimeType,
  });
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
}

class _Retryable {
  _Retryable({
    required this.kind,
    this.id,
    this.petId,
    this.mimeType,
    this.bytes,
  });
  final String kind;
  final DocumentId? id;
  final PetId? petId;
  final MimeType? mimeType;
  final List<int>? bytes;
}

/// Household web files: always download; no durable copy. REQ-WEB-001 / REQ-DOC-005
class HouseholdWebFileClient {
  HouseholdWebFileClient({
    required this.api,
    required this.upload,
  });

  final HouseholdFileApi api;
  final HouseholdDocumentUpload upload;
  bool online = true;
  bool archived = false;
  String? error;
  bool get canRetry => _retry != null;
  final List<_ListedFile> _listed = [];
  _Retryable? _retry;
  static const int _maxListed = 100000;

  void rememberListed(
    DocumentId id,
    PetId petId, {
    MimeType mimeType = MimeType.pdf,
  }) {
    assert(id.value.isNotEmpty, 'pre: id');
    assert(_listed.length < _maxListed, 'pre: listed bounded');
    _listed.add(_ListedFile(id: id, petId: petId, mimeType: mimeType));
    assert(_listed.isNotEmpty, 'post: listed');
  }

  List<DocumentId> get listedIds => [for (final row in _listed) row.id];

  Future<void> refreshListed() async {
    if (!online) {
      error = 'List requires internet';
      return;
    }
    final rows = await api.list();
    _listed.clear();
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      assert(n < max, 'pre: bounded');
      n++;
      rememberListed(row.id, row.petId, mimeType: row.mimeType);
    }
    error = null;
  }

  PetId? petOf(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
      assert(n < max, 'pre: bounded');
      n++;
      if (row.id == id) return row.petId;
    }
    return null;
  }

  MimeType mimeOf(DocumentId id) {
    const max = 100000;
    var n = 0;
    for (final row in _listed) {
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
    final bytes = await api.download(id);
    assert(bytes.isNotEmpty, 'post: downloaded');
    return bytes;
  }

  Future<void> add({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
  }) async {
    if (!_allowWrite(id, petId, mimeType, bytes, 'add')) return;
    await _uploadNow(id, petId, mimeType, bytes);
  }

  Future<void> replace({
    required DocumentId oldId,
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
  }) async {
    if (!_allowWrite(id, petId, mimeType, bytes, 'replace')) return;
    await api.delete(oldId);
    _forget(oldId);
    await _uploadNow(id, petId, mimeType, bytes);
  }

  Future<void> delete(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    if (archived) {
      error = 'Archived pet is view-only';
      return;
    }
    if (!online) {
      error = 'Delete requires internet';
      _retry = _Retryable(kind: 'delete', id: id);
      return;
    }
    error = null;
    _retry = null;
    await api.delete(id);
    _forget(id);
    assert(!await api.exists(id), 'post: deleted');
  }

  Future<void> retry() async {
    final pending = _retry;
    if (pending == null) return;
    if (pending.kind == 'delete' && pending.id != null) {
      await delete(pending.id!);
      return;
    }
    await add(
      id: pending.id!,
      petId: pending.petId!,
      mimeType: pending.mimeType!,
      bytes: pending.bytes!,
    );
  }

  bool _allowWrite(
    DocumentId id,
    PetId petId,
    MimeType mimeType,
    List<int> bytes,
    String kind,
  ) {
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
  ) async {
    try {
      final prepared = await upload.prepare(
        id: id,
        petId: petId,
        mimeType: mimeType,
        bytes: bytes,
        kind: LocalDocKind.petDocument,
      );
      await api.upload(
        id: id,
        bytes: prepared.bytes,
        mimeType: prepared.mimeType,
        petId: petId,
      );
      rememberListed(id, petId, mimeType: prepared.mimeType);
      error = null;
      _retry = null;
      assert(await api.exists(id), 'post: uploaded');
    } on FileTooLargeException {
      error = 'File exceeds 10 MB';
    } on UnsupportedDocumentTypeException {
      error = 'File type is not allowed';
    } on HeicConversionFailedException {
      await api.upload(
        id: id,
        bytes: bytes,
        mimeType: MimeType.heic,
        petId: petId,
      );
      rememberListed(id, petId, mimeType: MimeType.jpeg);
      error = null;
      _retry = null;
    } catch (_) {
      error = 'Upload failed; retry';
      _retry = _Retryable(
        kind: 'add',
        id: id,
        petId: petId,
        mimeType: mimeType,
        bytes: bytes,
      );
    }
  }

  void _forget(DocumentId id) {
    _listed.removeWhere((row) => row.id == id);
  }
}
