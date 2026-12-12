// [BM-064] admin handoff PNG presence
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Admin PNGs are produced by mobile storyboard harness (shared ScreenCatalog).
/// This test asserts docs artifacts exist after the mobile capture run.
void main() {
  test('admin handoff PNGs exist in docs/design-handoff/png', () {
    final dir = Directory('../../docs/design-handoff/png');
    final needed = [
      'admin|admin_login|empty|en.png',
      'admin|admin_login|error|en.png',
      'admin|admin_login|happy|en.png',
      'admin|catalog|happy|en.png',
      'admin|catalog|error|en.png',
    ];
    for (final name in needed) {
      final f = File('${dir.path}/$name');
      expect(f.existsSync(), isTrue, reason: name);
      expect(f.lengthSync(), greaterThan(500), reason: name);
    }
  });
}
