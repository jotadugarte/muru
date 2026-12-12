import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/primer_producto_flow.dart';

/// Primer producto entry (profile, feeding, calendar, Salud, local docs).
void main() {
  final db = MuruDatabase.memory();
  final controller = PrimerProductoController(
    repo: CimientosRepository(db),
    calendarPush: ExternalCalendarPushService(
      google: InMemoryExternalCalendar(ExternalCalendarProvider.google),
      apple: InMemoryExternalCalendar(ExternalCalendarProvider.apple),
    ),
    documentStore: LocalDocumentStore(limit: StorageBytes(5 * 1024 * 1024)),
  );
  runApp(MaterialApp(home: PrimerProductoHome(controller: controller)));
}
