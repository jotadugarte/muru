import 'dart:typed_data';

import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/household_file_sync.dart';

import 'household_web_files.dart';

/// Household web ZIP. Needs internet; no durable copy. REQ-DOC-003 / REQ-WEB-001
class HouseholdWebZipExporter {
  HouseholdWebZipExporter({
    required this.files,
    required this.api,
    this.beforeWrite,
  });

  final HouseholdWebFileClient files;
  final HouseholdFileApi api;
  final Future<void> Function()? beforeWrite;
  String? error;
  static const int _maxDocs = 100000;

  Future<Uint8List?> exportHousehold() async {
    error = null;
    if (!files.online) {
      error = 'ZIP requires internet';
      return null;
    }
    await files.refreshListed(flushWrites: await _writesAllowed());
    if (files.error != null) {
      error = files.error;
      return null;
    }
    final downloaded = await _downloadListed();
    return _pack(downloaded, const HouseholdExportScope());
  }

  Future<Uint8List?> exportPet(PetId petId) async {
    error = null;
    if (!files.online) {
      error = 'ZIP requires internet';
      return null;
    }
    await files.refreshListed(flushWrites: await _writesAllowed());
    if (files.error != null) {
      error = files.error;
      return null;
    }
    final downloaded = await _downloadListed(petId: petId);
    return _pack(downloaded, PetExportScope(petId));
  }

  Future<bool> _writesAllowed() async {
    try {
      await beforeWrite?.call();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<({DocumentId id, List<int> bytes, PetId petId})>>
      _downloadListed({PetId? petId}) async {
    final downloaded = <({DocumentId id, List<int> bytes, PetId petId})>[];
    final ids = petId == null ? files.listedIds : files.list(petId);
    var n = 0;
    for (final id in ids) {
      if (n >= _maxDocs) break;
      assert(n < _maxDocs, 'pre: bounded');
      n++;
      final owner = files.petOf(id);
      if (owner == null || owner.value.trim().isEmpty) continue;
      try {
        final bytes = await api.download(id);
        downloaded.add((id: id, bytes: bytes, petId: owner));
      } catch (_) {
        error = 'Some household files could not be downloaded';
      }
    }
    return downloaded;
  }

  Uint8List? _pack(
    List<({DocumentId id, List<int> bytes, PetId petId})> downloaded,
    ExportScope scope,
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
          kind: files.kindOf(item.id),
        ),
      );
      bytesByPath[path.value] = item.bytes;
    }
    return _encode(store, bytesByPath, scope);
  }

  Uint8List? _encode(
    LocalDocumentStore store,
    Map<String, List<int>> bytesByPath,
    ExportScope scope,
  ) {
    final pkg = ExportPackage.plan(
      store: store,
      scope: scope,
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
