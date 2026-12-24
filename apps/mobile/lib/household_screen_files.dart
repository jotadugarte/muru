import 'package:muru_domain/muru_domain.dart';

import 'household_file_sync.dart';

/// Pending upload/delete still keeps the local file. REQ-DOC-005
bool householdFileWritePending(String? err) =>
    err != null && err.contains('pending');

/// Caregiver screen port for household file add/open/delete. REQ-DOC-005
abstract class HouseholdScreenFiles {
  Future<String?> addDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    required LocalDocKind kind,
  });

  Future<List<int>?> openDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required LocalDocKind kind,
  });

  Future<String?> deleteDocument(DocumentId id);

  Future<void> refreshListed();

  List<DocumentId> takeFinishedDeletes();

  DocumentId? get lastAddedDocumentId;
}

class MobileHouseholdScreenFiles implements HouseholdScreenFiles {
  MobileHouseholdScreenFiles(this.client, {this.beforeWrite});
  final HouseholdFileMobileClient client;
  final Future<void> Function()? beforeWrite;
  DocumentId? _lastAddedDocumentId;

  @override
  DocumentId? get lastAddedDocumentId => _lastAddedDocumentId;

  @override
  Future<String?> addDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    required LocalDocKind kind,
  }) async {
    try {
      await beforeWrite?.call();
    } catch (_) {
      return 'Could not confirm household session; retry';
    }
    await client.add(
      id: id,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      kind: kind,
    );
    _lastAddedDocumentId = id;
    return client.warning;
  }

  @override
  Future<List<int>?> openDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required LocalDocKind kind,
  }) async {
    final cached = client.localBytes(id);
    if (cached != null && !_looksLikeHeic(cached)) return cached;
    if (!client.online) {
      if (cached != null && _looksLikeHeic(cached)) return null;
      return cached;
    }
    try {
      await client.openRemote(
        id: id,
        petId: petId,
        mimeType: mimeType,
        kind: kind,
      );
    } catch (_) {
      return null;
    }
    final opened = client.localBytes(id);
    if (opened != null && _looksLikeHeic(opened)) return null;
    return opened;
  }

  @override
  Future<String?> deleteDocument(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    await client.delete(id);
    if (client.warning != null) return client.warning;
    assert(client.localBytes(id) == null, 'post: local copy gone');
    return null;
  }

  @override
  Future<void> refreshListed() => client.refreshListed();

  @override
  List<DocumentId> takeFinishedDeletes() => client.takeFinishedDeletes();
}

bool _looksLikeHeic(List<int> bytes) {
  if (bytes.length < 12) return false;
  return bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70;
}
