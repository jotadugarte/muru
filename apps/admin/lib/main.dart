import 'package:flutter/material.dart';
import 'package:muru_admin/catalog_console.dart';
import 'package:muru_admin/admin_api.dart';

void main() {
  // Default to in-memory fake for local smoke; wire HTTP client in deploy env.
  final controller = CatalogConsoleController(api: FakeAdminApiClient());
  runApp(AdminApp(controller: controller));
}
