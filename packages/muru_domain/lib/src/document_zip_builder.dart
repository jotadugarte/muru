import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'document_export.dart';
import 'local_document.dart';

/// Builds ZIP bytes from a planned [ExportPackage] (REQ-DOC-003).
/// Temp ZIP bytes are returned to the caller; they must not inflate the
/// LocalDocumentStore byte budget.
class DocumentZipBuilder {
  DocumentZipBuilder();

  /// [bytesForPath] supplies on-device file bytes for included entries.
  Uint8List build({
    required ExportPackage package,
    required List<int> Function(FilePath path) bytesForPath,
  }) {
    assert(!package.isEmpty, 'pre: package has includable files');
    final archive = Archive();
    const max = 100000;
    var n = 0;
    for (final entry in package.included) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      final bytes = bytesForPath(entry.sourcePath);
      archive.addFile(
        ArchiveFile(entry.zipRelativePath, bytes.length, bytes),
      );
      n++;
    }
    final manifest = utf8.encode(_manifestJson(package));
    archive.addFile(
      ArchiveFile('manifest.json', manifest.length, manifest),
    );
    final encoded = ZipEncoder().encode(archive);
    assert(encoded != null && encoded.isNotEmpty, 'post: zip bytes');
    return Uint8List.fromList(encoded!);
  }

  String _manifestJson(ExportPackage package) {
    final rows = <Map<String, Object?>>[];
    const max = 100000;
    var i = 0;
    for (final e in package.entries) {
      if (i >= max) break;
      assert(i < max, 'pre: bounded');
      rows.add({
        'id': e.id.value,
        'petId': e.petId.value,
        'kind': e.kind.name,
        'mime': e.mimeType.name,
        'path': e.zipRelativePath,
        'size': e.size.value,
        'skippedMissing': e.skippedMissing,
      });
      i++;
    }
    return jsonEncode({'entries': rows});
  }
}
