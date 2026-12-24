import 'dart:typed_data';

import 'package:muru_domain/muru_domain.dart';

import 'household_file_sync.dart';

/// Phone ZIP of household files. REQ-DOC-003
class HouseholdMobileZipExporter {
  HouseholdMobileZipExporter({required this.files, this.beforeWrite});

  final HouseholdFileMobileClient files;
  final Future<void> Function()? beforeWrite;
  String? warning;
  static const int _maxDocs = 100000;

  Future<Uint8List?> exportHousehold() =>
      exportScope(const HouseholdExportScope());

  Future<Uint8List?> exportPet(PetId petId) => exportScope(PetExportScope(petId));

  Future<Uint8List?> exportScope(ExportScope scope) async {
    warning = null;
    if (files.online) {
      try {
        await files.refreshListed(flushWrites: await _writesAllowed());
        if (files.warning != null) {
          warning = 'Some household files are missing from this phone';
        }
        await _downloadMissing();
      } catch (_) {
        warning = 'Some household files are missing from this phone';
      }
    }
    final pkg = ExportPackage.plan(
      store: files.store,
      scope: scope,
      fileExists: (path) => _bytesFor(path) != null,
    );
    if (pkg.warnings.isNotEmpty) {
      warning = 'Some household files are missing from this phone';
    }
    if (pkg.isEmpty) return null;
    final zip = DocumentZipBuilder().build(
      package: pkg,
      bytesForPath: (path) => _bytesFor(path) ?? const [],
    );
    assert(zip.isNotEmpty, 'post: zip bytes');
    return zip;
  }

  Future<bool> _writesAllowed() async {
    try {
      await beforeWrite?.call();
      return true;
    } catch (error) {
      return !'$error'.contains('session lookup failed');
    }
  }

  Future<void> _downloadMissing() async {
    final docs = files.store.allLocalDocuments();
    var n = 0;
    for (final doc in docs) {
      if (n >= _maxDocs) break;
      assert(n < _maxDocs, 'pre: bounded');
      n++;
      if (files.localBytes(doc.id) != null) continue;
      try {
        await files.openRemote(
          id: doc.id,
          petId: doc.petId,
          mimeType: doc.mimeType,
          kind: doc.kind,
        );
      } catch (_) {
        warning = 'Some household files are missing from this phone';
      }
    }
  }

  List<int>? _bytesFor(FilePath path) {
    final docs = files.store.allLocalDocuments();
    var n = 0;
    for (final doc in docs) {
      if (n >= _maxDocs) break;
      assert(n < _maxDocs, 'pre: bounded');
      n++;
      if (doc.path.value != path.value) continue;
      final bytes = files.localBytes(doc.id);
      if (bytes != null && _looksLikeHeic(bytes)) return null;
      return bytes;
    }
    return null;
  }

  bool _looksLikeHeic(List<int> bytes) {
    if (bytes.length < 12) return false;
    return bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70;
  }
}
