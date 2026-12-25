import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_mobile/household_file_sync.dart';

class _HoldListApi extends FakeHouseholdFileApi {
  final listStarted = Completer<void>();
  final releaseList = Completer<void>();

  @override
  Future<List<HouseholdFileListing>> list() async {
    final rows = await super.list();
    if (!listStarted.isCompleted) listStarted.complete();
    await releaseList.future;
    return rows;
  }
}

void main() {
  test('[REQ-WEB-001] web stale list refresh after delete does not restore the listed id',
      () async {
    final api = _HoldListApi();
    final client = HouseholdWebFileClient(
      api: api,
      upload: HouseholdDocumentUpload(
        maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
        heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
      ),
    );
    await api.upload(
      id: DocumentId('web-list'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    final refresh = client.refreshListed();
    await api.listStarted.future;
    await client.delete(DocumentId('web-list'));
    api.releaseList.complete();
    await refresh;
    expect(api.remote.containsKey('web-list'), isFalse);
    expect(client.listedIds, isEmpty);
  });
}
