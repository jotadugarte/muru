import 'package:muru_domain/muru_domain.dart';

/// Browser-local document bytes (FC-2=B / D3-4=A). Same API as mobile store;
/// does not claim cross-device sync.
class BrowserLocalDocumentStore extends LocalDocumentStore {
  BrowserLocalDocumentStore({required super.limit});

  static const guidance =
      'Files stay in this browser only — they do not sync to your phone.';
}
