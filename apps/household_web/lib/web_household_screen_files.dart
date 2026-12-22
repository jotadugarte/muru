import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_screen_files.dart';

import 'household_web_files.dart';

/// Web screens always download; no durable copy. REQ-WEB-001
class WebHouseholdScreenFiles implements HouseholdScreenFiles {
  WebHouseholdScreenFiles(this.client);
  final HouseholdWebFileClient client;

  @override
  Future<String?> addDocument({
    required DocumentId id,
    required PetId petId,
    required MimeType mimeType,
    required List<int> bytes,
    required LocalDocKind kind,
  }) async {
    await client.add(
      id: id,
      petId: petId,
      mimeType: mimeType,
      bytes: bytes,
      kind: kind,
    );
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
    await client.delete(id);
    return client.error;
  }

  @override
  Future<void> refreshListed() => client.refreshListed();
}
