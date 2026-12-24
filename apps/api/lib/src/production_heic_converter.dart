import 'dart:io';

import 'package:muru_domain/muru_domain.dart';

/// Production HEIC→JPEG using libheif (`heif-convert`). REQ-DOC-001 / REQ-DOC-006
class ProductionHeicConverter implements HeicConverter {
  @override
  Future<List<int>> toJpeg(List<int> heicBytes) async {
    assert(heicBytes.isNotEmpty, 'pre: heic bytes');
    final dir = await Directory.systemTemp.createTemp('muru-heic-');
    try {
      final input = File('${dir.path}/in.heic');
      final output = File('${dir.path}/out.jpg');
      await input.writeAsBytes(heicBytes, flush: true);
      final result = await Process.run('heif-convert', [
        input.path,
        output.path,
      ]);
      final jpeg = await _readJpeg(output, dir);
      if (result.exitCode != 0 || jpeg == null) {
        throw HeicConversionFailedException();
      }
      assert(jpeg.length > 3, 'post: jpeg bytes');
      return jpeg;
    } on HeicConversionFailedException {
      rethrow;
    } catch (_) {
      throw HeicConversionFailedException();
    } finally {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  }

  Future<List<int>?> _readJpeg(File output, Directory dir) async {
    File? found;
    if (await output.exists()) {
      found = output;
    } else {
      final sibling = File('${dir.path}/out-1.jpg');
      if (await sibling.exists()) found = sibling;
    }
    if (found == null) return null;
    final jpeg = await found.readAsBytes();
    if (jpeg.length < 3 || jpeg[0] != 0xFF || jpeg[1] != 0xD8) return null;
    return jpeg;
  }
}
