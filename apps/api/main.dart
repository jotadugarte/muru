import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/sync_http.dart';

/// Dart Frog custom entry. Production refuses to listen when Postgres
/// host, database, user, or password is missing. REQ-ARCH-002
Future<HttpServer> run(Handler handler, InternetAddress ip, int port) {
  requireProductionPostgresSettings();
  return serve(handler, ip, port);
}
