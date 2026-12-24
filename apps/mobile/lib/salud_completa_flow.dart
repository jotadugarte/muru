import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/household_file_delete_confirm.dart';
import 'package:muru_mobile/household_screen_files.dart';

/// Non-layout Salud completa controller. REQ-SAL-002…008
class SaludCompletaController {
  SaludCompletaController({
    required this.repo,
    required this.documentStore,
    required this.roster,
    required this.actor,
    this.householdFiles,
  });

  final CimientosRepository repo;
  final LocalDocumentStore documentStore;
  final PetRoster roster;
  final ParticipantId actor;
  final HouseholdScreenFiles? householdFiles;

  final MinimalSaludLedger salud = MinimalSaludLedger();
  final ClinicalNoteBook notes = ClinicalNoteBook();
  final LabResultBook labs = LabResultBook();
  final TreatmentPlanBook plans = TreatmentPlanBook();
  WeightChartService? chart;

  String? status;
  PetId? selectedPetId;
  static const antiDiagnosisCopy =
      'Records only — Müru never diagnoses or changes treatments.';

  SaludWriteGate get _gate => SaludWriteGate(roster: roster);

  Future<void> ensurePet({required bool archived}) async {
    try {
      final hid = roster.householdId;
      final existing = await repo.getHousehold(hid);
      if (existing == null) {
        await repo.createHouseholdWithOwner(
          userId: UserId('u-sc'),
          email: EmailAddress('sc@muru.app'),
          householdId: hid,
          participantId: actor,
          passwordHash: CaregiverPasswordHasher().hash('demo-password'),
        );
      }
      final pet = PetProfile(
        id: PetId('pet-sc'),
        householdId: hid,
        species: SpeciesCode('cat'),
        name: 'Luna',
        physique: '',
        ageLabel: '',
        personality: '',
        likes: '',
        fears: '',
        treatsToysFood: '',
        careInstructions: '',
        medicalNotes: '',
        photo: PhotoRef(''),
        archived: archived,
        preferredWeightUnit: WeightUnit.kg,
      );
      if (roster.contains(pet.id)) {
        if (archived && !roster.isArchived(pet.id)) {
          roster.archive(petId: pet.id, actor: actor);
        } else if (!archived && roster.isArchived(pet.id)) {
          roster.restore(petId: pet.id, actor: actor);
        }
      } else if (archived) {
        roster.seedExisting(pet);
      } else {
        roster.addActive(pet);
      }
      await repo.upsertPetProfile(pet, writtenAt: DateTime.now().toUtc());
      selectedPetId = pet.id;
      chart = WeightChartService(preferredUnit: pet.preferredWeightUnit);
      status = archived ? 'pet-archived' : 'pet-ready';
    } catch (e) {
      status = 'pet-error:$e';
    }
  }

  Future<void> addWeightSample({required double kg}) async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final entry = WeightEntry(
      id: WeightEntryId('w-${DateTime.now().microsecondsSinceEpoch}'),
      petId: petId,
      amount: WeightAmount(value: kg, unit: WeightUnit.kg),
      recordedAt: DateTime.now().toUtc(),
    );
    chart ??= WeightChartService(preferredUnit: WeightUnit.kg);
    chart!.add(entry);
    await repo.saveWeightEntry(entry);
    status = 'weight-saved';
  }

  Future<void> addMedHistory() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final active = ActiveMedication(
      id: MedicationId('m-active'),
      petId: petId,
      name: 'Gabapentin',
      doseText: '50mg',
      status: MedicationStatus.active,
    );
    final done = ActiveMedication(
      id: MedicationId('m-done'),
      petId: petId,
      name: 'Old course',
      doseText: '1 tab',
      status: MedicationStatus.completed,
      endedAt: DateTime.utc(2026, 11, 1),
    );
    salud.addMedication(active);
    salud.addMedication(done);
    await repo.saveMedication(active);
    await repo.saveMedication(done);
    status = 'med-history-saved';
  }

  Future<void> addClinicalNote() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final note = ClinicalNote(
      id: ClinicalNoteId('n1'),
      petId: petId,
      author: actor,
      label: ClinicalNoteLabel.diagnosisRecord,
      body: 'Caregiver-recorded diagnosis note',
      recordedAt: DateTime.now().toUtc(),
    );
    notes.add(note);
    await repo.saveClinicalNote(note);
    status = 'note-saved';
  }

  Future<void> addLab() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final vault = healthVault();
    final lab = LabResult(
      id: LabResultId('lab1'),
      petId: petId,
      title: 'CBC',
      recordedAt: DateTime.now().toUtc(),
      analytes: [LabAnalyte(name: 'WBC', valueText: '10', unitText: 'k')],
      attachmentId: vault.isEmpty ? null : vault.first.id,
    );
    labs.add(lab);
    await repo.saveLabResult(lab);
    status = 'lab-saved';
  }

  Future<void> addTreatmentPlan() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final plan = TreatmentPlanRecord(
      id: TreatmentPlanId('tp1'),
      petId: petId,
      name: 'Otitis course',
      instructions: '1 drop BID',
      startsAt: DateTime.now().toUtc(),
      status: TreatmentPlanStatus.active,
    );
    plans.add(plan);
    await repo.saveTreatmentPlan(plan);
    status = 'plan-saved';
  }

  Future<void> addHealthDoc() async {
    assert(householdFiles != null || documentStore.limit.value > 0, 'pre: store');
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final bytes = <int>[0x25, 0x50, 0x44, 0x46, ...List<int>.filled(16, 1)];
    var id = DocumentId('health-${DateTime.now().microsecondsSinceEpoch}');
    final files = householdFiles;
    String? err;
    if (files != null) {
      err = await files.addDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.pdf,
        bytes: bytes,
        kind: LocalDocKind.health,
      );
      id = files.lastAddedDocumentId ?? id;
      if (err != null && !householdFileWritePending(err)) {
        status = err;
        return;
      }
    }
    final doc = LocalDocument(
      id: id,
      petId: petId,
      mimeType: MimeType.pdf,
      path: FilePath('/docs/${id.value}.pdf'),
      size: StorageBytes(20),
      kind: LocalDocKind.health,
    );
    documentStore.add(doc);
    await repo.saveLocalDocumentMeta(doc);
    status = err ?? 'health-doc-saved';
    assert(status != null, 'post: health-doc-saved');
  }

  /// REQ-DOC-005 / OS-7 — confirmed delete of a health vault household file
  Future<void> deleteHealthDoc() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'salud-readonly';
      return;
    }
    final vault = healthVault();
    if (vault.isEmpty) {
      status = 'need-doc';
      return;
    }
    final id = vault.first.id;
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
    if (err == null || !householdFileWritePending(err)) {
      await repo.deleteLocalDocumentMeta(id);
      labs.markAttachmentMissing(id);
    }
    final missing = labs.forPet(petId).any((lab) => lab.attachmentMissing);
    status = missing
        ? 'health-doc-deleted; attachment missing'
        : (err ?? 'health-doc-deleted');
    assert(healthVault().every((d) => d.id != id), 'post: deleted');
  }

  List<WeightChartPoint> chartPoints() {
    final petId = selectedPetId;
    if (petId == null || chart == null) return const [];
    return chart!.seriesFor(petId);
  }

  List<ActiveMedication> activeMeds() {
    final petId = selectedPetId;
    if (petId == null) return const [];
    return salud.activeMedications(petId);
  }

  List<LocalDocument> healthVault() {
    final petId = selectedPetId;
    if (petId == null) return const [];
    return documentStore.healthVaultFor(petId);
  }

  /// After a list refresh, a lab PDF deleted on another device is missing. REQ-SAL-005
  Future<void> markLabsMissingWhenFileGone() async {
    final files = householdFiles;
    if (files == null) return;
    const max = 5000;
    var n = 0;
    for (final lab in labs.all) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final id = lab.attachmentId;
      if (id == null) continue;
      if (!files.fileConfirmedGone(id)) continue;
      await repo.markLabAttachmentsMissing(id);
      labs.markAttachmentMissing(id);
    }
    assert(n <= max, 'post: labs scanned');
  }
}

/// Custom line chart — no third-party chart package (FC-S5=A).
class SimpleWeightLineChart extends StatelessWidget {
  const SimpleWeightLineChart({super.key, required this.points});

  final List<WeightChartPoint> points;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 300.0;
        return CustomPaint(
          painter: _WeightLinePainter(points),
          size: Size(width, 120),
        );
      },
    );
  }
}

class _WeightLinePainter extends CustomPainter {
  _WeightLinePainter(this.points);
  final List<WeightChartPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final paint = Paint()
      ..color = const Color(0xFF2F6F4E)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final values = _chartValues(points);
    final times = _chartTimes(points);
    if (values.isEmpty || times.isEmpty) return;
    canvas.drawPath(
      _weightPath(size, values, times),
      paint,
    );
  }

  List<double> _chartValues(List<WeightChartPoint> points) {
    final out = <double>[];
    const max = 500;
    var n = 0;
    for (final p in points) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(p.amount.value);
    }
    return out;
  }

  List<double> _chartTimes(List<WeightChartPoint> points) {
    final out = <double>[];
    const max = 500;
    var n = 0;
    for (final p in points) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(p.at.millisecondsSinceEpoch.toDouble());
    }
    return out;
  }

  double _minOf(List<double> values) {
    var minV = values.first;
    const max = 500;
    var n = 0;
    for (final v in values) {
      if (n >= max) break;
      n++;
      if (v < minV) minV = v;
    }
    return minV;
  }

  double _maxOf(List<double> values) {
    var maxV = values.first;
    const max = 500;
    var n = 0;
    for (final v in values) {
      if (n >= max) break;
      n++;
      if (v > maxV) maxV = v;
    }
    return maxV;
  }

  Path _weightPath(Size size, List<double> values, List<double> times) {
    final minV = _minOf(values);
    final maxV = _maxOf(values);
    final minT = _minOf(times);
    final maxT = _maxOf(times);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : (maxV - minV);
    final timeSpan = (maxT - minT).abs() < 1 ? 1.0 : (maxT - minT);
    final path = Path();
    const max = 500;
    var n = 0;
    for (var i = 0; i < values.length && i < times.length; i++) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final x = values.length == 1
          ? size.width / 2
          : size.width * ((times[i] - minT) / timeSpan);
      final y = size.height - ((values[i] - minV) / span) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _WeightLinePainter oldDelegate) =>
      oldDelegate.points != points;
}

class SaludCompletaHome extends StatefulWidget {
  const SaludCompletaHome({super.key, required this.controller});

  final SaludCompletaController controller;

  @override
  State<SaludCompletaHome> createState() => _SaludCompletaHomeState();
}

class _SaludCompletaHomeState extends State<SaludCompletaHome> {
  @override
  void initState() {
    super.initState();
    _refreshListed();
  }

  Future<void> _refreshListed() async {
    final files = widget.controller.householdFiles;
    await files?.refreshListed();
    if (files != null) {
      const max = 10000;
      var n = 0;
      for (final id in files.takeFinishedDeletes()) {
        if (n >= max) break;
        n++;
        await widget.controller.repo.deleteLocalDocumentMeta(id);
        widget.controller.labs.markAttachmentMissing(id);
      }
      await widget.controller.markLabsMissingWhenFileGone();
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
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.appTitleSaludCompleta ??
              'Müru · Salud completa',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            SaludCompletaController.antiDiagnosisCopy,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          ..._saludActions(c),
          const SizedBox(height: 12),
          Text('Active meds: ${c.activeMeds().length}'),
          Text('Health vault: ${c.healthVault().length}'),
          if (c.labs.forPet(c.selectedPetId ?? PetId('pet-sc')).any(
                (lab) => lab.attachmentMissing,
              ))
            const Text('Lab attachment missing'),
          SizedBox(
            height: 120,
            child: SimpleWeightLineChart(points: c.chartPoints()),
          ),
          if (c.status != null) Text('Status: ${c.status}'),
        ],
      ),
    );
  }

  List<Widget> _saludActions(SaludCompletaController c) {
    return [
      FilledButton(
        onPressed: () => _run(() => c.ensurePet(archived: false)),
        child: const Text('Open active pet'),
      ),
      FilledButton(
        onPressed: () => _run(() => c.ensurePet(archived: true)),
        child: const Text('Open archived pet'),
      ),
      FilledButton(
        onPressed: () => _run(() => c.addWeightSample(kg: 4.8)),
        child: const Text('Add weight'),
      ),
      FilledButton(
        onPressed: () => _run(c.addMedHistory),
        child: const Text('Save med history'),
      ),
      FilledButton(
        onPressed: () => _run(c.addClinicalNote),
        child: const Text('Add clinical note'),
      ),
      FilledButton(
        onPressed: () => _run(c.addLab),
        child: const Text('Add lab result'),
      ),
      FilledButton(
        onPressed: () => _run(c.addTreatmentPlan),
        child: const Text('Add treatment plan'),
      ),
      FilledButton(
        onPressed: () => _run(c.addHealthDoc),
        child: const Text('Add health vault doc'),
      ),
      FilledButton(
        onPressed: () => _run(() async {
          final ok = await confirmHouseholdFileDelete(context);
          if (!ok) return;
          await c.deleteHealthDoc();
        }),
        child: const Text('Delete household file'),
      ),
    ];
  }
}
