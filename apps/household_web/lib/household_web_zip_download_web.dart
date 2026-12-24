import 'dart:html' as html;
import 'dart:typed_data';

Future<void> downloadHouseholdZip(Uint8List bytes, String filename) async {
  assert(bytes.isNotEmpty, 'pre: zip bytes');
  assert(filename.isNotEmpty, 'pre: filename');
  final blob = html.Blob([bytes], 'application/zip');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..download = filename
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
}
