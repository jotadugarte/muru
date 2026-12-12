import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Raster no-polish storyboard PNGs without Flutter goldens (VM-safe).
class RasterStoryboard {
  RasterStoryboard({
    required this.outputDir,
  });

  final Directory outputDir;

  Future<File> write(ScreenCatalogEntry entry) async {
    final width = entry.surface == HandoffSurface.admin ? 1280 : 390;
    final height = entry.surface == HandoffSurface.admin ? 800 : 844;
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(250, 250, 250));

    // App bar
    img.fillRect(
      image,
      x1: 0,
      y1: 0,
      x2: width,
      y2: 56,
      color: img.ColorRgb8(30, 60, 90),
    );
    _text(image, 12, 20, _title(entry), img.ColorRgb8(255, 255, 255));

    var y = 70;
    if (entry.state == HandoffStateKind.empty ||
        entry.state == HandoffStateKind.error) {
      final banner = entry.state == HandoffStateKind.empty
          ? img.ColorRgb8(230, 230, 230)
          : img.ColorRgb8(255, 220, 220);
      img.fillRect(image, x1: 0, y1: y, x2: width, y2: y + 64, color: banner);
      _text(
        image,
        12,
        y + 12,
        entry.state == HandoffStateKind.empty ? 'EMPTY' : 'ERROR',
        img.ColorRgb8(20, 20, 20),
      );
      _text(
        image,
        12,
        y + 36,
        entry.state == HandoffStateKind.empty
            ? 'Empty state - nothing to show yet'
            : 'Error state - action could not complete',
        img.ColorRgb8(40, 40, 40),
      );
      y += 76;
    }

    final ink = img.ColorRgb8(20, 20, 20);
    for (final line in <String>[
      'module: ${entry.module}',
      'state: ${entry.state.name}',
      'locale: ${entry.locale}',
      '',
      ..._wrap(entry.descriptionEs, 42),
      '',
      'Records only - Muru never diagnoses.',
      '',
      ..._actions(entry).map((a) => '[ $a ]'),
      '',
      'Status: ${_status(entry)}',
    ]) {
      _text(image, 12, y, line, ink);
      y += 18;
      if (y > height - 24) break;
    }

    final bytes = Uint8List.fromList(img.encodePng(image));
    assert(bytes.length > 500, 'post: png size');
    await outputDir.create(recursive: true);
    final file = File('${outputDir.path}/${entry.pngFileName}');
    await file.writeAsBytes(bytes, flush: true);
    assert(file.existsSync(), 'post: written');
    return file;
  }

  Future<List<File>> writeAll(Iterable<ScreenCatalogEntry> entries) async {
    final out = <File>[];
    for (final e in entries.take(500)) {
      out.add(await write(e));
    }
    return out;
  }

  void _text(img.Image image, int x, int y, String text, img.Color color) {
    img.drawString(
      image,
      text,
      font: img.arial14,
      x: x,
      y: y,
      color: color,
    );
  }

  List<String> _wrap(String text, int width) {
    final words = text.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';
    for (final w in words.take(200)) {
      final next = current.isEmpty ? w : '$current $w';
      if (next.length > width) {
        if (current.isNotEmpty) lines.add(current);
        current = w;
      } else {
        current = next;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines;
  }

  String _title(ScreenCatalogEntry entry) {
    switch (entry.module) {
      case 'cimientos':
        return entry.locale == 'es' ? 'Muru - Cimientos' : 'Muru - Foundations';
      case 'primer':
        return 'Muru - Primer producto';
      case 'salud':
        return 'Muru - Salud completa';
      case 'incidents':
        return entry.locale == 'es' ? 'Muru - Incidencias' : 'Muru - Incidents';
      case 'care_tasks':
        return entry.locale == 'es'
            ? 'Muru - Tareas de cuidado'
            : 'Muru - Care tasks';
      case 'history':
        return entry.locale == 'es' ? 'Muru - Historial' : 'Muru - History';
      case 'expenses':
        return entry.locale == 'es' ? 'Muru - Gastos' : 'Muru - Expenses';
      case 'services':
        return entry.locale == 'es' ? 'Muru - Servicios' : 'Muru - Services';
      case 'soft_gate':
        return 'Feature soft-gate';
      case 'admin_login':
      case 'catalog':
        return 'Muru plan catalog admin';
      default:
        return 'Muru';
    }
  }

  List<String> _actions(ScreenCatalogEntry entry) {
    switch (entry.module) {
      case 'cimientos':
        return ['Create household', 'Show invite code', 'Sync'];
      case 'primer':
        return ['Save profile', 'Log feeding', 'Save doc'];
      case 'salud':
        return ['Open pet', 'Save weight', 'Health vault'];
      case 'incidents':
        return entry.state == HandoffStateKind.prompt
            ? ['Mark did not eat', 'Yes log incident', 'No thanks']
            : ['Quick save', 'More information'];
      case 'care_tasks':
        return ['Open active pet', 'Complete care task'];
      case 'history':
        return ['Clinical filter', 'Open weight'];
      case 'expenses':
        return ['Set currency', 'Save shared expense'];
      case 'services':
        return entry.state == HandoffStateKind.stub
            ? ['Attempt in-app booking']
            : ['Save contact', 'Open booking URL'];
      case 'soft_gate':
        return ['Open AI', 'Open Plus permissions'];
      case 'admin_login':
        return ['Login'];
      case 'catalog':
        return ['Save free', 'Save family'];
      default:
        return ['Action'];
    }
  }

  String _status(ScreenCatalogEntry entry) {
    switch (entry.state) {
      case HandoffStateKind.empty:
        return 'empty';
      case HandoffStateKind.error:
        return 'error';
      case HandoffStateKind.prompt:
        return 'feeding-prompt';
      case HandoffStateKind.stub:
        return 'no-marketplace';
      case HandoffStateKind.happy:
        return 'ok';
    }
  }
}
