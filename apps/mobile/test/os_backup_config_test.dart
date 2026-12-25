import 'package:flutter_test/flutter_test.dart';
import 'package:muru_mobile/os_backup_config.dart';

/// REQ-DOC-004 — OS backup inclusion hooks
void main() {
  test('[REQ-DOC-004] documents included; never claims Müru cloud binary backup', () {
    const config = OsBackupConfig();
    expect(config.documentsIncludedInOsBackup, isTrue);
    expect(config.claimsMuruCloudBinaryBackup, isFalse);
  });
}
