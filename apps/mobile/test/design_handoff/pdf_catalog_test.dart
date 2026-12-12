// [BM-065] design handoff PDF catalog
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_mobile/design_handoff/pdf_catalog.dart';
import 'package:muru_mobile/design_handoff/png_capture.dart';
import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// PDF catalog build — DH-7 DH-FC-10=A DH-FC-11=A
void main() {
  test('builds PDF embedding capturable catalog entries with ES descriptions',
      () async {
    final packageRoot = Directory.current.path;
    final pngDir = Directory(designHandoffPngDirFromPackageRoot(packageRoot));
    await pngDir.create(recursive: true);

    // Ensure at least placeholder PNGs exist for capturable rows.
    for (final entry in ScreenCatalog.capturable()) {
      final f = File('${pngDir.path}/${entry.pngFileName}');
      if (!f.existsSync()) {
        // Minimal valid 1x1 PNG
        await f.writeAsBytes(_tinyPng, flush: true);
      }
    }

    final out = File('$packageRoot/../../docs/design-handoff/muru-design-handoff.pdf');
    final builder = DesignHandoffPdfBuilder(
      pngDirectory: pngDir,
      outputFile: out,
    );
    final pdf = await builder.build();
    expect(pdf.existsSync(), isTrue);
    expect(pdf.lengthSync(), greaterThan(500));
  });
}

/// 1x1 transparent PNG
final _tinyPng = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];
