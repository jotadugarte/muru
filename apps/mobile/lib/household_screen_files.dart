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

  bool isUploadPending(DocumentId id);

  bool hasLocalCopy(DocumentId id);

  /// True only after a successful list refresh shows the file is gone.
  bool fileConfirmedGone(DocumentId id);
}

/// Network loss is offline, not a failed household session. REQ-DOC-005
bool householdSessionUnreachable(Object error) {
  const needles = [
    'SocketException',
    'ClientException',
    'Failed host lookup',
    'Connection refused',
    'Network is unreachable',
    'Connection reset',
    'Connection timed out',
    'HandshakeException',
  ];
  final text = '$error';
  const max = 8;
  var n = 0;
  for (final needle in needles) {
    if (n >= max) break;
    assert(n < max, 'pre: bounded');
    n++;
    if (text.contains(needle)) return true;
  }
  return false;
}

class MobileHouseholdScreenFiles implements HouseholdScreenFiles {
  MobileHouseholdScreenFiles(
    this.client, {
    this.beforeWrite,
    this.applyCatalogCap,
    this.afterRefresh,
  });
  final HouseholdFileMobileClient client;
  final Future<void> Function()? beforeWrite;
  final Future<void> Function()? applyCatalogCap;
  Future<void> Function()? afterRefresh;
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
    final blocked = await _confirmWrite();
    if (blocked != null) return blocked;
    await applyCatalogCap?.call();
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
    final blocked = await _confirmWrite();
    if (blocked != null) return blocked;
    await client.delete(id);
    if (client.warning != null) return client.warning;
    assert(client.localBytes(id) == null, 'post: local copy gone');
    return null;
  }

  @override
  Future<void> refreshListed() async {
    var flushWrites = true;
    try {
      await beforeWrite?.call();
    } catch (_) {
      flushWrites = false;
    }
    await applyCatalogCap?.call();
    await client.refreshListed(flushWrites: flushWrites);
    await afterRefresh?.call();
  }

  @override
  List<DocumentId> takeFinishedDeletes() => client.takeFinishedDeletes();

  @override
  bool isUploadPending(DocumentId id) =>
      client.pendingUploads.contains(id.value);

  @override
  bool hasLocalCopy(DocumentId id) => client.localBytes(id) != null;

  @override
  bool fileConfirmedGone(DocumentId id) => client.fileConfirmedGone(id);

  Future<String?> _confirmWrite() async {
    try {
      await beforeWrite?.call();
      return null;
    } catch (error) {
      if (householdSessionUnreachable(error)) client.online = false;
      // Phone add/delete may stay local while offline. REQ-DOC-005
      if (!client.online) return null;
      return 'Could not confirm household session; retry';
    }
  }
}

bool _looksLikeHeic(List<int> bytes) {
  if (bytes.length < 12) return false;
  return bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70;
}
