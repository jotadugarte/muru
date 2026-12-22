import 'local_document.dart';
import 'value_objects.dart';

/// REQ-DOC-003 — household vs single-pet export scope.
sealed class ExportScope {
  const ExportScope();
}

class HouseholdExportScope extends ExportScope {
  const HouseholdExportScope();
}

class PetExportScope extends ExportScope {
  PetExportScope(this.petId);
  final PetId petId;
}

/// One row in the export manifest (REQ-DOC-003).
class ExportManifestEntry {
  ExportManifestEntry({
    required this.id,
    required this.petId,
    required this.kind,
    required this.mimeType,
    required this.zipRelativePath,
    required this.size,
    required this.skippedMissing,
    required this.sourcePath,
  });

  final DocumentId id;
  final PetId petId;
  final LocalDocKind kind;
  final MimeType mimeType;
  final String zipRelativePath;
  final StorageBytes size;
  final bool skippedMissing;
  final FilePath sourcePath;
}

/// Planned local-document ZIP contents (no structured household dump).
/// REQ-DOC-003 / BE-FC-6=A
class ExportPackage {
  ExportPackage({
    required this.scope,
    required this.entries,
  }) : assert(entries.length <= 5000, 'pre: bounded entries');

  final ExportScope scope;
  final List<ExportManifestEntry> entries;

  bool get isEmpty =>
      entries.isEmpty || entries.every((e) => e.skippedMissing);

  List<ExportManifestEntry> get included =>
      entries.where((e) => !e.skippedMissing).toList();

  List<ExportManifestEntry> get warnings =>
      entries.where((e) => e.skippedMissing).toList();

  /// Plans ZIP membership from the on-device store. Missing files → skip+warn.
  static ExportPackage plan({
    required LocalDocumentStore store,
    required ExportScope scope,
    required bool Function(FilePath path) fileExists,
    String Function(PetId petId)? petFolderName,
  }) {
    final selected = _select(store, scope);
    final entries = <ExportManifestEntry>[];
    const max = 5000;
    var i = 0;
    for (final doc in selected) {
      assert(i < max, 'pre: bounded');
      final folder = petFolderName?.call(doc.petId) ?? doc.petId.value;
      final name = _fileName(doc);
      final relative = '$folder/$name';
      final missing = !fileExists(doc.path);
      entries.add(
        ExportManifestEntry(
          id: doc.id,
          petId: doc.petId,
          kind: doc.kind,
          mimeType: doc.mimeType,
          zipRelativePath: relative,
          size: doc.size,
          skippedMissing: missing,
          sourcePath: doc.path,
        ),
      );
      i++;
    }
    final pkg = ExportPackage(scope: scope, entries: entries);
    assert(pkg.entries.length == selected.length, 'post: one entry per doc');
    return pkg;
  }

  static List<LocalDocument> _select(
    LocalDocumentStore store,
    ExportScope scope,
  ) {
    final all = store.allLocalDocuments();
    return switch (scope) {
      HouseholdExportScope() => all,
      PetExportScope(:final petId) =>
        all.where((d) => d.petId == petId).toList(),
    };
  }

  static String _fileName(LocalDocument doc) {
    final ext = switch (doc.mimeType) {
      MimeType.pdf => 'pdf',
      MimeType.jpeg => 'jpg',
      MimeType.png => 'png',
      MimeType.heic => 'jpg',
    };
    return '${doc.kind.name}-${doc.id.value}.$ext';
  }
}

/// REQ-DOC-004 — guidance must not imply server sync of binaries.
class OsBackupGuidance {
  const OsBackupGuidance({
    required this.includeDocumentsInOsBackup,
  });

  /// Platform should retain app document files in iCloud / Google backup.
  final bool includeDocumentsInOsBackup;

  bool get impliesServerBinarySync => false;
}
