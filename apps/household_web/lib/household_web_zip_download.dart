import 'dart:typed_data';

import 'household_web_zip_download_stub.dart'
    if (dart.library.html) 'household_web_zip_download_web.dart' as impl;

/// Browser download of a household ZIP. REQ-DOC-003
Future<void> downloadHouseholdZip(Uint8List bytes, String filename) {
  return impl.downloadHouseholdZip(bytes, filename);
}
