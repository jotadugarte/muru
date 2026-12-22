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
    final store = LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024));
    final bytesByPath = <String, List<int>>{};
    final ids = files.listedIds;
    var n = 0;
    for (final id in ids) {
      assert(n < _maxDocs, 'pre: bounded');
      n++;
      final bytes = await api.download(id);
      final petId = files.petOf(id) ?? PetId('unknown');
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
