import 'package:muru_domain/muru_domain.dart';

/// Browser-local document bytes (FC-2=B / D3-4=A). Same API as mobile store;
/// does not claim cross-device sync.
class BrowserLocalDocumentStore extends LocalDocumentStore {
  BrowserLocalDocumentStore({required super.limit});

  static const guidance =
      'Household files live in Müru and show on every device. This browser always downloads a file when you open it and does not keep a copy. Files are encrypted.';
}
