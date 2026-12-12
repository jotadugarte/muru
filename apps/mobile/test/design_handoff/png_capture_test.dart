// [BM-063] design handoff PNG capture
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_mobile/design_handoff/png_capture.dart';
import 'package:muru_mobile/design_handoff/raster_storyboard.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Raster storyboard PNGs (no Flutter golden / toImage) — DH-2=A DH-3=B
void main() {
  test('writes capturable PNGs under docs/design-handoff/png', () async {
    final packageRoot = Directory.current.path;
    final docsPng = Directory(designHandoffPngDirFromPackageRoot(packageRoot));
    final raster = RasterStoryboard(outputDir: docsPng);
    final rows = ScreenCatalog.capturable();
    expect(rows, isNotEmpty);

    final files = await raster.writeAll(rows);
    expect(files.length, rows.length);
    for (final f in files) {
      expect(f.existsSync(), isTrue, reason: f.path);
      expect(f.lengthSync(), greaterThan(500), reason: f.path);
    }
  });
}
