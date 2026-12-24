import 'exceptions.dart';
import 'value_objects.dart';

enum MimeType {
  pdf,
  jpeg,
  png,
  heic;

  bool get isUploadAllowed =>
      this == pdf || this == jpeg || this == png || this == heic;

  bool get isStoredHouseholdType =>
      this == pdf || this == jpeg || this == png;

  static MimeType fromWire(String raw) {
    for (final value in MimeType.values) {
      if (value.name == raw) return value;
    }
    throw UnsupportedDocumentTypeException();
  }
}

/// SC-2=A / REQ-SAL-007 — `petDocument` = general; `health` = vault filter.
enum LocalDocKind { petDocument, health, profilePhoto }

class DocumentId {
  DocumentId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('DocumentId required');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is DocumentId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class FilePath {
  FilePath(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('FilePath required');
  }
  final String value;
}

class StorageBytes {
  StorageBytes(this.value) {
    if (value < 0) throw ArgumentError('bytes >= 0');
  }
  final int value;

  StorageBytes operator +(StorageBytes other) =>
      StorageBytes(value + other.value);
}

class LocalDocument {
  LocalDocument({
    required this.id,
    required this.petId,
    required this.mimeType,
    required this.path,
    required this.size,
    required this.kind,
  });
  final DocumentId id;
  final PetId petId;
  final MimeType mimeType;
  final FilePath path;
  final StorageBytes size;
  final LocalDocKind kind;
}

/// Household file metadata + optional local copy. REQ-DOC-001 / REQ-DOC-007
class LocalDocumentStore {
  LocalDocumentStore({required StorageBytes limit}) : _maxFileSize = limit;
  StorageBytes _maxFileSize;
  StorageBytes get limit => _maxFileSize;

  void applyLimit(StorageBytes limit) {
    assert(limit.value > 0, 'pre: limit');
    _maxFileSize = limit;
    assert(_maxFileSize.value == limit.value, 'post: limit applied');
  }
  final Map<String, LocalDocument> _docs = {};
  final Map<String, LocalDocument> _photos = {};
  static const int _maxDocs = 100000;

  StorageBytes get totalBytes {
    var sum = 0;
    const max = 100000;
    var n = 0;
    for (final d in _docs.values) {
      if (n >= max) break;
      sum += d.size.value;
      n++;
    }
    for (final p in _photos.values) {
      if (n >= max) break;
      sum += p.size.value;
      n++;
    }
    return StorageBytes(sum);
  }

  void add(LocalDocument doc) {
    assert(_docs.length < _maxDocs, 'pre: docs bounded');
    if (_docs.containsKey(doc.id.value)) {
      return; // OS-FC-2=A first successful store wins
    }
    _ensureFileFits(doc.size);
    if (!doc.mimeType.isStoredHouseholdType) {
      throw UnsupportedDocumentTypeException();
    }
    _docs[doc.id.value] = doc;
    assert(_docs.containsKey(doc.id.value), 'post: added');
  }

  /// Already stored household files stay listable/openable after a cap shrink.
  /// REQ-DOC-007
  void rememberStored(LocalDocument doc) {
    assert(_docs.length < _maxDocs, 'pre: docs bounded');
    if (_docs.containsKey(doc.id.value)) return;
    if (!doc.mimeType.isStoredHouseholdType) {
      throw UnsupportedDocumentTypeException();
    }
    _docs[doc.id.value] = doc;
    assert(_docs.containsKey(doc.id.value), 'post: remembered');
  }

  void delete(DocumentId id) {
    assert(id.value.isNotEmpty, 'pre: id');
    _docs.remove(id.value);
    _photos.removeWhere((_, photo) => photo.id == id);
    assert(!_docs.containsKey(id.value), 'post: deleted');
  }

  /// Lowering the plan cap keeps already stored larger files. OS-FC-4=A
  void applyPlanMaxFileSize(StorageBytes next) {
    assert(next.value > 0, 'pre: max > 0');
    _maxFileSize = next;
    assert(_maxFileSize.value == next.value, 'post: cap updated');
  }

  void setProfilePhoto({
    required PetId petId,
    required FilePath path,
    required StorageBytes size,
    required MimeType mimeType,
  }) {
    _ensureFileFits(size);
    _photos[petId.value] = LocalDocument(
      id: DocumentId('photo-${petId.value}'),
      petId: petId,
      mimeType: mimeType,
      path: path,
      size: size,
      kind: LocalDocKind.profilePhoto,
    );
  }

  List<LocalDocument> documentsFor(PetId petId) =>
      _docs.values.where((d) => d.petId == petId).toList();

  /// Health vault = filter over same store / byte budget (SC-2=A).
  List<LocalDocument> healthVaultFor(PetId petId) => _docs.values
      .where((d) => d.petId == petId && d.kind == LocalDocKind.health)
      .toList();

  LocalDocument? profilePhoto(PetId petId) => _photos[petId.value];

  /// All on-device docs including profile photos (REQ-DOC-003 export).
  List<LocalDocument> allLocalDocuments() {
    final out = <LocalDocument>[];
    const max = 100000;
    var n = 0;
    for (final d in _docs.values) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      out.add(d);
      n++;
    }
    for (final p in _photos.values) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      out.add(p);
      n++;
    }
    return out;
  }

  /// Binary payloads are never LWW-synced; bytes use household upload. REQ-SYNC-002
  List<Never> syncableBinaryPayloads() => const [];

  List<LocalDocument> metadataForSync() => _docs.values.toList();

  void _ensureFileFits(StorageBytes incoming) {
    if (incoming.value > _maxFileSize.value) {
      throw FileTooLargeException();
    }
  }
}
