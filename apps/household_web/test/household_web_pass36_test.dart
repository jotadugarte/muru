import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/production_heic_converter_stub.dart';

class _SlowRejectDeleteApi extends FakeHouseholdFileApi {
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> delete(DocumentId id) async {
    started.complete();
    await release.future;
    throw HouseholdFileRejectedException('forbidden');
  }
}

void main() {
  test('[REQ-WEB-001] in-flight web delete is not treated as a confirmed missing file',
      () async {
    final api = _SlowRejectDeleteApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: ProductionHeicConverter(),
      ),
    );
    await client.add(
      id: DocumentId('race-del'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
    );
    await client.refreshListed();
    expect(client.fileConfirmedGone(DocumentId('race-del')), isFalse);
    final deleting = client.delete(DocumentId('race-del'));
    await api.started.future;
    await client.refreshListed();
    expect(client.fileConfirmedGone(DocumentId('race-del')), isFalse);
    api.release.complete();
    await deleting;
    await client.refreshListed();
    expect(api.remote.containsKey('race-del'), isTrue);
    expect(client.fileConfirmedGone(DocumentId('race-del')), isFalse);
  });
}
