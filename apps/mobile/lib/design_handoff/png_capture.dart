import 'dart:io';

import 'package:flutter/widgets.dart';

/// Key for the handoff capture boundary (DH-2=A).
const handoffCaptureKey = ValueKey<String>('handoff-capture');

String designHandoffPngDirFromPackageRoot(String packageRoot) {
  assert(packageRoot.isNotEmpty, 'pre: packageRoot');
  return '$packageRoot/../../docs/design-handoff/png';
}

/// Golden filename without `|` (Flutter goldens path-safe).
String goldenSafeName(String pngFileName) {
  assert(pngFileName.endsWith('.png'), 'pre: png');
  return pngFileName.replaceAll('|', '__');
}

/// Copies updated goldens into docs/design-handoff/png with catalog names.
Future<void> syncGoldensToDocs({
  required Directory goldensDir,
  required Directory docsPngDir,
  required Iterable<String> pngFileNames,
}) async {
  assert(goldensDir.existsSync(), 'pre: goldens');
  await docsPngDir.create(recursive: true);
  for (final name in pngFileNames.take(500)) {
    final src = File('${goldensDir.path}/${goldenSafeName(name)}');
    assert(src.existsSync(), 'pre: golden $name');
    final dest = File('${docsPngDir.path}/$name');
    await src.copy(dest.path);
    assert(dest.existsSync() && dest.lengthSync() > 100, 'post: docs png $name');
  }
}
