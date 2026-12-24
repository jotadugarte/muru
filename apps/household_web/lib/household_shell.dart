import 'package:flutter/material.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/care_tasks_flow.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_mobile/expenses_flow.dart';
import 'package:muru_mobile/feature_soft_gate_flow.dart';
import 'package:muru_mobile/history_flow.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';
import 'package:muru_mobile/services_flow.dart';

import 'household_web_documents_home.dart';
import 'household_web_files.dart';
import 'household_web_zip.dart';

/// Minimal menu to all Done caregiver modules. D3-5=A / REQ-WEB-001
class HouseholdShell extends StatefulWidget {
  const HouseholdShell({
    super.key,
    required this.cimientos,
    required this.primer,
    required this.salud,
    required this.incidents,
    required this.careTasks,
    required this.history,
    required this.expenses,
    required this.services,
    required this.softGate,
    required this.zip,
    this.files,
    this.petArchived,
    this.afterDelete,
    this.beforeWrite,
  });

  final CimientosFlowController cimientos;
  final PrimerProductoController primer;
  final SaludCompletaController salud;
  final IncidentsController incidents;
  final CareTasksController careTasks;
  final HistoryController history;
  final ExpensesController expenses;
  final ServicesController services;
  final FeatureSoftGateController softGate;
  final HouseholdWebZipExporter zip;
  final HouseholdWebFileClient? files;
  final Future<bool> Function(PetId petId)? petArchived;
  final Future<void> Function(DocumentId id)? afterDelete;
  final Future<void> Function()? beforeWrite;

  static const moduleIds = <String>[
    'cimientos',
    'primer',
    'salud',
    'incidents',
    'care_tasks',
    'history',
    'expenses',
    'services',
    'soft_gate',
    'documents',
  ];

  @override
  State<HouseholdShell> createState() => _HouseholdShellState();
}

class _HouseholdShellState extends State<HouseholdShell> {
  int _index = 0;

  List<({String id, String label, Widget page})> _destinations() {
    return [
      (
        id: 'cimientos',
        label: 'Hogar',
        page: CimientosHome(controller: widget.cimientos),
      ),
      (
        id: 'primer',
        label: 'Mascotas',
        page: PrimerProductoHome(controller: widget.primer),
      ),
      (
        id: 'salud',
        label: 'Salud',
        page: SaludCompletaHome(controller: widget.salud),
      ),
      (
        id: 'incidents',
        label: 'Incidencias',
        page: IncidentsHome(controller: widget.incidents),
      ),
      (
        id: 'care_tasks',
        label: 'Tareas',
        page: CareTasksHome(controller: widget.careTasks),
      ),
      (
        id: 'history',
        label: 'Historial',
        page: HistoryHome(controller: widget.history),
      ),
      (
        id: 'expenses',
        label: 'Gastos',
        page: ExpensesHome(controller: widget.expenses),
      ),
      (
        id: 'services',
        label: 'Servicios',
        page: ServicesHome(controller: widget.services),
      ),
      (
        id: 'soft_gate',
        label: 'Planes',
        page: FeatureSoftGateHome(controller: widget.softGate),
      ),
      (
        id: 'documents',
        label: 'Documentos',
        page: HouseholdWebDocumentsHome(
          zip: widget.zip,
          files: widget.files,
          petArchived: widget.petArchived,
          afterDelete: widget.afterDelete,
          beforeWrite: widget.beforeWrite,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations();
    return Scaffold(
      appBar: AppBar(title: const Text('Müru hogar', key: Key('shell-title'))),
      body: Row(
        children: [
          _nav(destinations),
          const VerticalDivider(width: 1),
          Expanded(
            child: KeyedSubtree(
              key: Key('module-${destinations[_index].id}'),
              child: destinations[_index].page,
            ),
          ),
        ],
      ),
    );
  }

  Widget _nav(List<({String id, String label, Widget page})> destinations) {
    return SizedBox(
      width: 160,
      child: ListView.builder(
        itemCount: destinations.length,
        itemBuilder: (context, i) {
          final d = destinations[i];
          return ListTile(
            key: Key('nav-${d.id}'),
            selected: _index == i,
            title: Text(d.label),
            onTap: () => setState(() => _index = i),
          );
        },
      ),
    );
  }
}
