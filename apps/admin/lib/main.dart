import 'package:flutter/material.dart';
import 'package:muru_admin/admin_api.dart';
import 'package:muru_admin/catalog_console.dart';

void main() {
  const apiBase = String.fromEnvironment(
    'MURU_API_BASE',
    defaultValue: 'http://localhost:8080',
  );
  final controller = CatalogConsoleController(
    api: HttpAdminApiClient(baseUrl: apiBase),
  );
  runApp(AdminApp(controller: controller));
}
