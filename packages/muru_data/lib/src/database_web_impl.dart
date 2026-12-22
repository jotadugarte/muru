import 'package:drift/drift.dart';
import 'package:drift/web.dart';

import 'database.dart';

/// IndexedDB-backed Drift on Flutter Web. D3-FC-2 / REQ-WEB-001
MuruDatabase createMuruWebDatabase({String name = 'muru'}) {
  return MuruDatabase(WebDatabase(name));
}
