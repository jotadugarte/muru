import 'package:muru_domain/muru_domain.dart';

/// Platform OS-backup inclusion defaults for local document bytes (REQ-DOC-004).
///
/// iOS: ensure document directories are not marked with
/// `NSURLIsExcludedFromBackupKey = true` unless intentionally opted out.
/// Android: include app files in Auto Backup / data extraction rules as allowed
/// by store policy — never imply server-side binary sync (FC-2=B).
class OsBackupConfig {
  const OsBackupConfig();

  OsBackupGuidance get guidance =>
      const OsBackupGuidance(includeDocumentsInOsBackup: true);

  /// Product default: document files should participate in device backup.
  bool get documentsIncludedInOsBackup =>
      guidance.includeDocumentsInOsBackup;

  bool get claimsMuruCloudBinaryBackup => guidance.impliesServerBinarySync;
}
