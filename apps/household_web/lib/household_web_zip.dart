import 'dart:typed_data';

import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

import 'household_web_files.dart';

/// Household web ZIP. Needs internet; no durable copy. REQ-DOC-003 / REQ-WEB-001
class HouseholdWebZipExporter {
  HouseholdWebZipExporter({required this.files, required this.api});

  final HouseholdWebFileClient files;
  final HouseholdFileApi api;
  String? error;
  static const int _maxDocs = 100000;

  Future<Uint8List?> exportHousehold() async {
    error = null;
    if (!files.online) {
      error = 'ZIP requires internet';
      return null;
    }
    await files.refreshListed();
    final downloaded = <({DocumentId id, List<int> bytes, PetId petId})>[];
    var cap = 1;
    final ids = files.listedIds;
    var n = 0;
    for (final id in ids) {
      if (n >= _maxDocs) break;
      assert(n < _maxDocs, 'pre: bounded');
      n++;
      final petId = files.petOf(id);
      if (petId == null || petId.value.trim().isEmpty) continue;
      try {
        final bytes = await api.download(id);
        if (bytes.length > cap) cap = bytes.length;
        downloaded.add((id: id, bytes: bytes, petId: petId));
      } catch (_) {
        error = 'Some household files could not be downloaded';
      }
    }
    final store = LocalDocumentStore(limit: StorageBytes(cap));
    final bytesByPath = <String, List<int>>{};
    n = 0;
    for (final item in downloaded) {
      if (n >= _maxDocs) break;
      n++;
      final id = item.id;
      final bytes = item.bytes;
      final petId = item.petId;
      final path = FilePath('/zip/${id.value}');
      store.add(
        LocalDocument(
          id: id,
          petId: petId,
          mimeType: files.mimeOf(id),
          path: path,
          size: StorageBytes(bytes.length),
          kind: LocalDocKind.petDocument,
        ),
      );
      bytesByPath[path.value] = bytes;
    }
    final pkg = ExportPackage.plan(
      store: store,
      scope: const HouseholdExportScope(),
      fileExists: (p) => bytesByPath.containsKey(p.value),
    );
    if (pkg.isEmpty) {
      error = 'No documents to export';
      return null;
    }
    final zip = DocumentZipBuilder().build(
      package: pkg,
      bytesForPath: (p) => bytesByPath[p.value] ?? const [],
    );
    assert(zip.isNotEmpty, 'post: zip bytes');
    return zip;
  }
}
