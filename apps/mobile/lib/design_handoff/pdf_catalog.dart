import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Builds muru-design-handoff.pdf from ScreenCatalog + PNG files (DH-7).
class DesignHandoffPdfBuilder {
  DesignHandoffPdfBuilder({
    required this.pngDirectory,
    required this.outputFile,
  });

  final Directory pngDirectory;
  final File outputFile;

  Future<File> build({
    List<ScreenCatalogEntry>? entries,
  }) async {
    assert(pngDirectory.existsSync(), 'pre: png dir');
    final catalog = entries ?? ScreenCatalog.capturable();
    assert(catalog.isNotEmpty, 'pre: catalog');

    final font = _loadUnicodeFont();
    final theme = font == null
        ? null
        : pw.ThemeData.withFont(base: font, bold: font);

    final doc = pw.Document(theme: theme);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          final widgets = <pw.Widget>[
            pw.Header(
              level: 0,
              child: pw.Text(_t('Müru — Design handoff para Ñata', font)),
            ),
            pw.Paragraph(
              text: _t(
                'Catálogo de pantallas (PNG) de la app móvil cuidadora y admin. '
                'Cada página dice qué hace la pantalla, qué partes tiene y cómo '
                'diseñarla. Los estados de error muestran fallo concreto + qué '
                'puede hacer el usuario (Reintentar / Cerrar). '
                'La app móvil es un conjunto de flows Home, no un shell único.',
                font,
              ),
            ),
          ];
          for (final entry in catalog.take(500)) {
            widgets.add(_pageBlock(entry, font));
          }
          return widgets;
        },
      ),
    );

    await outputFile.parent.create(recursive: true);
    final bytes = await doc.save();
    assert(bytes.isNotEmpty, 'post: pdf bytes');
    await outputFile.writeAsBytes(bytes, flush: true);
    assert(outputFile.existsSync(), 'post: pdf written');
    return outputFile;
  }

  pw.Font? _loadUnicodeFont() {
    const paths = <String>[
      '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
      '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
      '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
    ];
    for (final path in paths) {
      final file = File(path);
      if (!file.existsSync()) continue;
      final data = ByteData.sublistView(file.readAsBytesSync());
      return pw.Font.ttf(data);
    }
    return null;
  }

  String _t(String input, pw.Font? font) {
    if (font != null) return input;
    return _safePdfText(input);
  }

  String _safePdfText(String input) {
    return input
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('·', '-')
        .replaceAll('ü', 'u')
        .replaceAll('ú', 'u')
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ñ', 'n')
        .replaceAll('¿', '')
        .replaceAll('¡', '')
        .replaceAll('Ü', 'U')
        .replaceAll('Á', 'A')
        .replaceAll('É', 'E')
        .replaceAll('Í', 'I')
        .replaceAll('Ó', 'O')
        .replaceAll('Ñ', 'N');
  }

  String _humanTitle(ScreenCatalogEntry entry) {
    final stateLabel = switch (entry.state) {
      HandoffStateKind.happy => 'feliz / con datos',
      HandoffStateKind.empty => 'vacío',
      HandoffStateKind.error => 'ERROR',
      HandoffStateKind.prompt => 'prompt feeding',
      HandoffStateKind.stub => 'stub / sin marketplace',
    };
    return '${entry.module} — $stateLabel (${entry.locale})';
  }

  pw.Widget _pageBlock(ScreenCatalogEntry entry, pw.Font? font) {
    final pngPath = '${pngDirectory.path}/${entry.pngFileName}';
    final file = File(pngPath);
    final children = <pw.Widget>[
      pw.Header(
        level: 1,
        child: pw.Text(_t(_humanTitle(entry), font)),
      ),
      pw.Text(
        _t('Archivo: ${entry.pngFileName}', font),
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
      ),
      pw.SizedBox(height: 4),
      pw.Paragraph(text: _t(entry.descriptionEs, font)),
      pw.SizedBox(height: 8),
    ];
    if (file.existsSync()) {
      final img = pw.MemoryImage(file.readAsBytesSync());
      children.add(
        pw.Container(
          alignment: pw.Alignment.centerLeft,
          child: pw.Image(img, height: 300, fit: pw.BoxFit.contain),
        ),
      );
    } else {
      children.add(pw.Text(_t('[PNG missing: ${entry.pngFileName}]', font)));
    }
    children.add(pw.SizedBox(height: 16));
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: children,
    );
  }
}
