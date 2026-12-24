import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_screen_files.dart';

import 'household_web_files.dart';

/// Web screens always download; no durable copy. REQ-WEB-001
class WebHouseholdScreenFiles implements HouseholdScreenFiles {
  WebHouseholdScreenFiles(
    this.client, {
    this.beforeWrite,
    this.applyCatalogCap,
    this.afterRefresh,
    this.petArchived,
  });
  final HouseholdWebFileClient client;
  final Future<void> Function()? beforeWrite;
  final Future<void> Function()? applyCatalogCap;
  Future<void> Function()? afterRefresh;
  final Future<bool> Function(PetId petId)? petArchived;
  DocumentId? _lastAddedDocumentId;

  @override
  DocumentId? get lastAddedDocumentId => _lastAddedDocumentId;

  Future<void> _syncArchived(PetId? petId) async {
    final lookup = petArchived;
    if (lookup == null || petId == null) return;
    client.archived = await lookup(petId);
  }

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
    await _syncArchived(petId);
    await applyCatalogCap?.call();
    final retryId = client.canRetryAdd ? client.retryAddId : null;
    if (retryId != null) {
      await client.retry();
      _lastAddedDocumentId = retryId;
      return client.error;
    }
    await client.add(
      id: id,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      kind: kind,
    );
    _lastAddedDocumentId = id;
    return client.error;
  }

  @override
  Future<List<int>?> openDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required LocalDocKind kind,
  }) {
    return client.open(id);
  }

  @override
  Future<String?> deleteDocument(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    try {
      await beforeWrite?.call();
    } catch (_) {
      return 'Could not confirm household session; retry';
    }
    await _syncArchived(client.petOf(id));
    await client.delete(id);
    return client.error;
  }

  @override
  Future<void> refreshListed() async {
    var flushWrites = true;
    try {
      await beforeWrite?.call();
    } catch (_) {
      flushWrites = false;
    }
    await client.refreshListed(flushWrites: flushWrites);
    await afterRefresh?.call();
  }

  @override
  List<DocumentId> takeFinishedDeletes() => const [];

  @override
  bool isUploadPending(DocumentId id) => false;

  @override
  bool hasLocalCopy(DocumentId id) => client.listedIds.contains(id);

  @override
  bool fileConfirmedGone(DocumentId id) => client.fileConfirmedGone(id);
}
