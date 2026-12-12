import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Builds muru-design-handoff.pdf from ScreenCatalog + PNG files (DH-7, DH-FC-11=A).

String _safePdfText(String input) {
  // Helvetica lacks many Unicode glyphs; keep handoff readable in Latin-1-ish ASCII.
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
      .replaceAll('Ü', 'U')
      .replaceAll('Á', 'A')
      .replaceAll('É', 'E')
      .replaceAll('Í', 'I')
      .replaceAll('Ó', 'O')
      .replaceAll('Ñ', 'N');
}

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

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          final widgets = <pw.Widget>[
            pw.Header(
              level: 0,
              child: pw.Text('Muru - Design handoff'),
            ),
            pw.Paragraph(
              text:
                  'Catalogo de pantallas (PNG) de la app movil cuidadora y admin. '
                  'La app movil es un conjunto de flows Home, no un shell unico de navegacion. '
                  'Estados: happy / empty / error (+ prompts/stubs). Descripciones en espanol.',
            ),
          ];
          for (final entry in catalog.take(500)) {
            widgets.add(_pageBlock(entry));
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

  pw.Widget _pageBlock(ScreenCatalogEntry entry) {
    final pngPath = '${pngDirectory.path}/${entry.pngFileName}';
    final file = File(pngPath);
    final children = <pw.Widget>[
      pw.Header(level: 1, child: pw.Text(_safePdfText(entry.id))),
      pw.Paragraph(text: _safePdfText(entry.descriptionEs)),
      pw.Text(
        'surface=${entry.surface.name} module=${entry.module} '
        'state=${entry.state.name} locale=${entry.locale}',
        style: const pw.TextStyle(fontSize: 9),
      ),
      pw.SizedBox(height: 8),
    ];
    if (file.existsSync()) {
      final img = pw.MemoryImage(file.readAsBytesSync());
      children.add(
        pw.Container(
          alignment: pw.Alignment.centerLeft,
          child: pw.Image(img, height: 280, fit: pw.BoxFit.contain),
        ),
      );
    } else {
      children.add(pw.Text('[PNG missing: ${entry.pngFileName}]'));
    }
    children.add(pw.SizedBox(height: 16));
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: children,
    );
  }
}
