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
    if (files.error != null) {
      error = files.error;
      return null;
    }
    final downloaded = await _downloadListed();
    return _pack(downloaded);
  }

  Future<List<({DocumentId id, List<int> bytes, PetId petId})>>
      _downloadListed() async {
    final downloaded = <({DocumentId id, List<int> bytes, PetId petId})>[];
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
        downloaded.add((id: id, bytes: bytes, petId: petId));
      } catch (_) {
        error = 'Some household files could not be downloaded';
      }
    }
    return downloaded;
  }

  Uint8List? _pack(
    List<({DocumentId id, List<int> bytes, PetId petId})> downloaded,
  ) {
    var cap = 1;
    var n = 0;
    for (final item in downloaded) {
      if (n >= _maxDocs) break;
      n++;
      if (item.bytes.length > cap) cap = item.bytes.length;
    }
    final store = LocalDocumentStore(limit: StorageBytes(cap));
    final bytesByPath = <String, List<int>>{};
    n = 0;
    for (final item in downloaded) {
      if (n >= _maxDocs) break;
      n++;
      final path = FilePath('/zip/${item.id.value}');
      store.add(
        LocalDocument(
          id: item.id,
          petId: item.petId,
          mimeType: files.mimeOf(item.id),
          path: path,
          size: StorageBytes(item.bytes.length),
          kind: LocalDocKind.petDocument,
        ),
      );
      bytesByPath[path.value] = item.bytes;
    }
    return _encode(store, bytesByPath);
  }

  Uint8List? _encode(
    LocalDocumentStore store,
    Map<String, List<int>> bytesByPath,
  ) {
    final pkg = ExportPackage.plan(
      store: store,
      scope: const HouseholdExportScope(),
      fileExists: (p) => bytesByPath.containsKey(p.value),
    );
    if (pkg.isEmpty) {
      error ??= 'No documents to export';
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
