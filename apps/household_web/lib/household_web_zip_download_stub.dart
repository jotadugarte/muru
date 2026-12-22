import 'dart:typed_data';

Future<void> downloadHouseholdZip(Uint8List bytes, String filename) async {
  assert(bytes.isNotEmpty, 'pre: zip bytes');
  assert(filename.isNotEmpty, 'pre: filename');
}
