import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_mobile/household_file_delete_confirm.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/household_zip_export.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';

/// Share egress for ZIP bytes (system share sheet in production).
typedef DocumentZipShare =
    Future<ShareOutcome> Function(Uint8List zipBytes, String filename);

enum ShareOutcome { shared, cancelled, failed }

/// REQ-DOC-003 / REQ-DOC-004 — Documents backup/export controller.
class DocumentBackupExportController {
  DocumentBackupExportController({
    required this.documentStore,
    required this.share,
    required this.fileExists,
    required this.bytesForPath,
    required this.actor,
    required this.householdParticipants,
    List<PetId> petIds = const [],
    this.osBackup = const OsBackupGuidance(includeDocumentsInOsBackup: true),
    this.householdZip,
    this.householdFiles,
    this.repo,
  })  : petIds = List<PetId>.of(petIds),
        assert(householdParticipants.length <= 500, 'pre: bounded members');

  final LocalDocumentStore documentStore;
  final DocumentZipShare share;
  final bool Function(FilePath path) fileExists;
  final List<int> Function(FilePath path) bytesForPath;
  final ParticipantId actor;

  /// Household Participantes allowed to export (BE-11=A: any member of this list).
  final List<ParticipantId> householdParticipants;
  final List<PetId> petIds;
  final OsBackupGuidance osBackup;
  final HouseholdMobileZipExporter? householdZip;
  final HouseholdScreenFiles? householdFiles;
  final CimientosRepository? repo;

  String? status;
  String? warn;
  ExportPackage? lastPackage;

  /// REQ-DOC-003 — per-pet ZIP uses saved household pets when production starts empty.
  Future<void> loadExportPets() async {
    final stored = repo;
    if (stored == null) return;
    final loaded = <PetId>[];
    final households = [
      HouseholdId('h-pp'),
      HouseholdId('h-sc'),
      HouseholdId('h-inc'),
    ];
    const maxHouseholds = 8;
    var hi = 0;
    for (final householdId in households) {
      if (hi >= maxHouseholds) break;
      hi++;
      final pets = await stored.petsFor(householdId);
      const maxPets = 100;
      var pi = 0;
      for (final pet in pets) {
        if (pi >= maxPets) break;
        pi++;
        loaded.add(pet.id);
      }
    }
    if (loaded.isEmpty) return;
    petIds
      ..clear()
      ..addAll(loaded);
  }

  bool get canExport {
    const max = 500;
    var i = 0;
    for (final p in householdParticipants) {
      if (i >= max) break;
      assert(i < max, 'pre: bounded');
      if (p == actor) return true;
      i++;
    }
    return false;
  }

  Future<void> exportHousehold() => _export(const HouseholdExportScope());

  Future<void> exportPet(PetId petId) => _export(PetExportScope(petId));

  Future<void> _export(ExportScope scope) async {
    if (!canExport) {
      status = 'forbidden';
      return;
    }
    warn = null;
    final zipClient = householdZip;
    if (zipClient != null) {
      await _exportHouseholdZip(zipClient, scope);
      return;
    }
    final pkg = ExportPackage.plan(
      store: documentStore,
      scope: scope,
      fileExists: fileExists,
    );
    lastPackage = pkg;
    if (pkg.isEmpty) {
      status = 'empty';
      return;
    }
    try {
      final zip = DocumentZipBuilder().build(
        package: pkg,
        bytesForPath: bytesForPath,
      );
      if (pkg.warnings.isNotEmpty) {
        warn = 'skipped';
      }
      final outcome = await share(zip, 'muru-documents.zip');
      status = switch (outcome) {
        ShareOutcome.shared => 'shared',
        ShareOutcome.cancelled => 'cancelled',
        ShareOutcome.failed => 'error',
      };
    } catch (_) {
      status = 'error';
    }
  }

  Future<void> _exportHouseholdZip(
    HouseholdMobileZipExporter zipClient,
    ExportScope scope,
  ) async {
    assert(canExport, 'pre: member may export');
    try {
      final zip = await zipClient.exportScope(scope);
      if (zipClient.warning != null) warn = 'skipped';
      if (zip == null) {
        status = 'empty';
        return;
      }
      final outcome = await share(zip, 'muru-documents.zip');
      status = switch (outcome) {
        ShareOutcome.shared => 'shared',
        ShareOutcome.cancelled => 'cancelled',
        ShareOutcome.failed => 'error',
      };
      assert(status != null, 'post: export status');
    } catch (_) {
      status = 'error';
    }
  }

  /// REQ-DOC-005 / OS-7 — confirmed delete of the last household file
  Future<void> deleteLastHouseholdFile() async {
    final target = _lastDeletableHouseholdFile();
    if (target == null) {
      status = 'need-doc';
      return;
    }
    if (await _archivedDeleteBlocked(target.petId)) {
      status = 'archived';
      return;
    }
    await _applyHouseholdFileDelete(target.id);
  }

  LocalDocument? _lastDeletableHouseholdFile() {
    final docs = <LocalDocument>[];
    const max = 100000;
    var n = 0;
    for (final d in documentStore.allLocalDocuments()) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      if (d.kind != LocalDocKind.profilePhoto) docs.add(d);
    }
    if (docs.isEmpty) return null;
    return docs.last;
  }

  Future<bool> _archivedDeleteBlocked(PetId petId) async {
    final profile = await repo?.getPetProfile(petId);
    return profile?.archived == true;
  }

  Future<void> _applyHouseholdFileDelete(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final files = householdFiles;
    String? err;
    if (files != null) {
      err = await files.deleteDocument(id);
      if (err != null && !householdFileWritePending(err)) {
        status = err;
        return;
      }
    }
    documentStore.delete(id);
    await _dropDeletedMeta(id, err);
    status = err ?? 'doc-deleted';
    assert(
      documentStore.allLocalDocuments().every((d) => d.id != id),
      'post: deleted',
    );
  }

  Future<void> _dropDeletedMeta(DocumentId id, String? err) async {
    final meta = repo;
    if (meta == null) return;
    if (err != null && householdFileWritePending(err)) return;
    await meta.deleteLocalDocumentMeta(id);
  }
}

class DocumentsBackupHome extends StatefulWidget {
  const DocumentsBackupHome({super.key, required this.controller});

  final DocumentBackupExportController controller;

  @override
  State<DocumentsBackupHome> createState() => _DocumentsBackupHomeState();
}

class _DocumentsBackupHomeState extends State<DocumentsBackupHome> {
  @override
  void initState() {
    super.initState();
    _refreshListed();
  }

  Future<void> _refreshListed() async {
    await widget.controller.householdZip?.files.flushPending();
    await widget.controller.loadExportPets();
    final files = widget.controller.householdFiles;
    await files?.refreshListed();
    final repo = widget.controller.repo;
    if (files != null && repo != null) {
      const max = 10000;
      var n = 0;
      for (final id in files.takeFinishedDeletes()) {
        if (n >= max) break;
        n++;
        await repo.deleteLocalDocumentMeta(id);
      }
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _run(Future<void> Function() action) async {
    await action();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleDocumentsBackup)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.osBackupGuidance),
          const SizedBox(height: 8),
          Text(l10n.exportCareWarning),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _run(c.exportHousehold),
            child: Text(l10n.exportHousehold),
          ),
          FilledButton(
            onPressed: () => _run(() async {
              final ok = await confirmHouseholdFileDelete(context);
              if (!ok) return;
              await c.deleteLastHouseholdFile();
            }),
            child: const Text('Delete household file'),
          ),
          for (final pet in c.petIds)
            FilledButton(
              onPressed: () => _run(() => c.exportPet(pet)),
              child: Text('${l10n.exportPet}: ${pet.value}'),
            ),
          if (c.status == 'empty') Text(l10n.exportEmpty),
          if (c.status == 'error') ...[
            Text(l10n.exportError),
            TextButton(
              onPressed: () => _run(c.exportHousehold),
              child: Text(l10n.exportRetry),
            ),
          ],
          if (c.status == 'shared') Text(l10n.exportShared),
          if (c.status == 'cancelled') Text(l10n.exportCancelled),
          if (c.warn == 'skipped') Text(l10n.exportWarnSkipped),
          if (c.status != null) Text('Status: ${c.status}'),
        ],
      ),
    );
  }
}

/// Minimal Settings shell (BE-FC-1=A) with backup/export shortcut (BE-12=C).
class SettingsHome extends StatelessWidget {
  const SettingsHome({super.key, required this.controller});

  final DocumentBackupExportController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.settingsBackupSection),
          const SizedBox(height: 8),
          Text(l10n.osBackupGuidance),
          ListTile(
            title: Text(l10n.openDocumentsBackup),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DocumentsBackupHome(controller: controller),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
