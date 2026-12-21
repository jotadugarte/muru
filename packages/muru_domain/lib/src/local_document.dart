import 'exceptions.dart';
import 'value_objects.dart';

enum MimeType { pdf, jpeg, png }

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

/// Device-local docs/photos; binary never synced (FC-2=B). REQ-DOC-001
class LocalDocumentStore {
  LocalDocumentStore({required this.limit});
  final StorageBytes limit;
  final Map<String, LocalDocument> _docs = {};
  final Map<String, LocalDocument> _photos = {};
  static const int _maxDocs = 5000;

  StorageBytes get totalBytes {
    var sum = 0;
    for (final d in _docs.values) {
      sum += d.size.value;
    }
    for (final p in _photos.values) {
      sum += p.size.value;
    }
    return StorageBytes(sum);
  }

  void add(LocalDocument doc) {
    assert(_docs.length < _maxDocs, 'pre: docs bounded');
    _ensureFits(doc.size);
    _docs[doc.id.value] = doc;
    assert(_docs.containsKey(doc.id.value), 'post: added');
  }

  void setProfilePhoto({
    required PetId petId,
    required FilePath path,
    required StorageBytes size,
    required MimeType mimeType,
  }) {
    final existing = _photos[petId.value];
    final delta = StorageBytes(
      size.value - (existing?.size.value ?? 0),
    );
    if (delta.value > 0) _ensureFits(delta);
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
    const max = 5000;
    var n = 0;
    for (final d in _docs.values) {
      assert(n < max, 'pre: bounded');
      out.add(d);
      n++;
    }
    for (final p in _photos.values) {
      assert(n < max, 'pre: bounded');
      out.add(p);
      n++;
    }
    return out;
  }

  /// Binary payloads are never syncable (FC-2=B).
  List<Never> syncableBinaryPayloads() => const [];

  List<LocalDocument> metadataForSync() => _docs.values.toList();

  void _ensureFits(StorageBytes incoming) {
    if (totalBytes.value + incoming.value > limit.value) {
      throw StorageLimitExceededException();
    }
  }
}
