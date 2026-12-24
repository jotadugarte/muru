import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/household_file_delete_confirm.dart';
import 'package:muru_mobile/household_screen_files.dart';

/// Non-layout Incidents controller. REQ-INC-001…005
class IncidentsController {
  IncidentsController({
    required this.repo,
    required this.roster,
    required this.actor,
    this.householdFiles,
  });

  final CimientosRepository repo;
  final PetRoster roster;
  final ParticipantId actor;
  final HouseholdScreenFiles? householdFiles;

  final IncidentBook book = IncidentBook();
  final FeedingBook feeding = FeedingBook();

  String? status;
  PetId? selectedPetId;
  IncidentKindCode selectedKind = IncidentKindCode.vomit;
  bool advancedOpen = false;
  bool alsoSaveToSalud = false;
  IncidentSeverity? selectedSeverity;
  int? durationMinutes;
  String? durationText;
  String? otherNote;
  DocumentId? photoDocumentId;
  int photoSizeBytes = 1;
  bool feedingPromptVisible = false;

  IncidentWriteGate get _gate => IncidentWriteGate(roster: roster);

  static String kindLabel(AppLocalizations l10n, IncidentKindCode kind) {
    switch (kind) {
      case IncidentKindCode.vomit:
        return l10n.incidentKindVomit;
      case IncidentKindCode.diarrhea:
        return l10n.incidentKindDiarrhea;
      case IncidentKindCode.didNotEat:
        return l10n.incidentKindDidNotEat;
      case IncidentKindCode.cough:
        return l10n.incidentKindCough;
      case IncidentKindCode.lethargy:
        return l10n.incidentKindLethargy;
      case IncidentKindCode.other:
        return l10n.incidentKindOther;
    }
  }

  Future<void> ensurePet({required bool archived}) async {
    try {
      final hid = roster.householdId;
      final existing = await repo.getHousehold(hid);
      if (existing == null) {
        await repo.createHouseholdWithOwner(
          userId: UserId('u-inc'),
          email: EmailAddress('inc@muru.app'),
          householdId: hid,
          participantId: actor,
          passwordHash: CaregiverPasswordHasher().hash('demo-password'),
        );
      }
      final pet = PetProfile(
        id: PetId('pet-inc'),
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
      status = archived ? 'pet-archived' : 'pet-ready';
    } catch (e) {
      status = 'pet-error:$e';
    }
  }

  Future<void> quickSave({String? kindLabelForBridge}) async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    if (!await _incidentWritable(petId)) return;
    if (!_otherNoteReady()) return;
    final stored = _storeIncidentDraft(petId, kindLabelForBridge);
    await _persistQuickIncident(petId, stored);
  }

  Future<bool> _incidentWritable(PetId petId) async {
    try {
      _gate.assertWritable(petId: petId, actor: actor);
      return true;
    } on ArchivedPetSaludWriteException {
      status = 'incident-readonly';
      return false;
    }
  }

  bool _otherNoteReady() {
    if (selectedKind != IncidentKindCode.other) return true;
    final trimmed = otherNote?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      status = 'need-other-note';
      return false;
    }
    return true;
  }

  IncidentNote? _incidentNote() {
    final trimmed = otherNote?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return IncidentNote(trimmed);
  }

  Incident _storeIncidentDraft(PetId petId, String? kindLabelForBridge) {
    final note = _incidentNote();
    final draft = Incident(
      id: IncidentId('inc-${DateTime.now().microsecondsSinceEpoch}'),
      petId: petId,
      author: actor,
      kind: selectedKind,
      occurredAt: DateTime.now().toUtc(),
      note: note,
      severity: advancedOpen ? selectedSeverity : null,
      durationMinutes: advancedOpen ? durationMinutes : null,
      durationText: advancedOpen ? durationText : null,
      photoDocumentId: advancedOpen ? photoDocumentId : null,
    );
    final bridgeBody = note?.value ?? kindLabelForBridge ?? draft.kind.wire;
    return book.addWithOptionalSaludBridge(
      incident: draft,
      alsoSaveToSalud: alsoSaveToSalud,
      bridgeBody: bridgeBody,
    );
  }

  Future<void> _persistQuickIncident(PetId petId, Incident stored) async {
    if (alsoSaveToSalud && stored.clinicalNoteId != null) {
      await repo.saveClinicalNote(book.notes.get(stored.clinicalNoteId!)!);
    }
    await _persistIncidentPhoto(petId, stored);
    await repo.saveIncident(stored);
    status = alsoSaveToSalud ? 'incident-saved-with-salud' : 'incident-saved';
  }

  Future<void> _persistIncidentPhoto(PetId petId, Incident stored) async {
    final photoId = stored.photoDocumentId;
    if (photoId == null) return;
    final size = photoSizeBytes < 1 ? 1 : photoSizeBytes;
    await repo.saveLocalDocumentMeta(
      LocalDocument(
        id: photoId,
        petId: petId,
        mimeType: MimeType.jpeg,
        path: FilePath('/cache/${photoId.value}'),
        size: StorageBytes(size),
        kind: LocalDocKind.petDocument,
      ),
    );
  }

  void toggleAdvanced() {
    advancedOpen = !advancedOpen;
    status = advancedOpen ? 'advanced-open' : 'advanced-closed';
  }

  void attachPhotoMeta() {
    photoDocumentId = DocumentId(
      'photo-${DateTime.now().microsecondsSinceEpoch}',
    );
    status = 'photo-meta-attached';
  }

  /// Upload incident photo bytes to the household store. REQ-INC-002 / REQ-DOC-005
  Future<void> attachPhoto() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'incident-readonly';
      return;
    }
    var id = DocumentId('photo-${DateTime.now().microsecondsSinceEpoch}');
    final bytes = <int>[0xFF, 0xD8, 0xFF, ...List<int>.filled(16, 1)];
    final files = householdFiles;
    String? err;
    if (files != null) {
      err = await files.addDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.jpeg,
        bytes: bytes,
        kind: LocalDocKind.petDocument,
      );
      id = files.lastAddedDocumentId ?? id;
      if (err != null && !householdFileWritePending(err)) {
        status = err;
        return;
      }
    }
    photoDocumentId = id;
    photoSizeBytes = bytes.length;
    status = err ?? 'photo-meta-attached';
    assert(photoDocumentId != null, 'post: photo id');
  }

  /// REQ-DOC-005 / OS-7 — confirmed delete of the incident photo household file
  Future<void> deletePhoto() async {
    final petId = selectedPetId;
    final id = photoDocumentId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    if (id == null) {
      status = 'need-doc';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'incident-readonly';
      return;
    }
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
    if (err == null || !householdFileWritePending(err)) {
      await repo.deleteLocalDocumentMeta(id);
    }
    photoDocumentId = null;
    status = err ?? 'photo-deleted';
    assert(photoDocumentId == null, 'post: photo gone');
  }

  Future<void> markDidNotEatFeeding() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    const scheduleId = 'feed-inc-morning';
    if (feeding.schedulesFor(petId).isEmpty) {
      final schedule = FeedingSchedule(
        id: FeedingScheduleId(scheduleId),
        petId: petId,
        label: 'morning',
        portion: PortionAmount(value: 50, unit: 'g'),
      );
      feeding.addSchedule(schedule);
      await repo.saveFeedingSchedule(schedule);
    }
    feeding.complete(
      scheduleId: FeedingScheduleId(scheduleId),
      petId: petId,
      outcome: FeedingOutcome.didNotEat,
      completedBy: actor,
      at: DateTime.now().toUtc(),
    );
    await repo.saveFeedingLog(
      FeedingLog(
        scheduleId: FeedingScheduleId(scheduleId),
        petId: petId,
        outcome: FeedingOutcome.didNotEat,
        completedBy: actor,
        at: DateTime.now().toUtc(),
      ),
    );
    const prompt = FeedingDidNotEatIncidentPrompt();
    feedingPromptVisible = prompt.shouldOffer(
      outcome: FeedingOutcome.didNotEat,
    );
    status = feedingPromptVisible ? 'feeding-prompt' : 'feeding-logged';
  }

  Future<void> acceptFeedingPrompt() async {
    final petId = selectedPetId;
    if (petId == null || !feedingPromptVisible) {
      status = 'no-prompt';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetSaludWriteException {
      status = 'incident-readonly';
      return;
    }
    const prompt = FeedingDidNotEatIncidentPrompt();
    final incident = prompt.accept(
      book: book,
      id: IncidentId('from-feed-${DateTime.now().microsecondsSinceEpoch}'),
      petId: petId,
      author: actor,
      occurredAt: DateTime.now().toUtc(),
    );
    await repo.saveIncident(incident);
    feedingPromptVisible = false;
    status = 'incident-from-feeding';
  }

  void declineFeedingPrompt() {
    const prompt = FeedingDidNotEatIncidentPrompt();
    prompt.decline();
    feedingPromptVisible = false;
    status = 'feeding-only';
  }
}

class IncidentsHome extends StatefulWidget {
  const IncidentsHome({super.key, required this.controller});

  final IncidentsController controller;

  @override
  State<IncidentsHome> createState() => _IncidentsHomeState();
}

class _IncidentsHomeState extends State<IncidentsHome> {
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
    final c = widget.controller;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleIncidents)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.antiDiagnosisCopy,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          _PetButtons(controller: c, l10n: l10n, onRun: _run),
          _KindChips(
            controller: c,
            l10n: l10n,
            onChanged: () => setState(() {}),
          ),
          _AdvancedSection(
            controller: c,
            l10n: l10n,
            onChanged: () => setState(() {}),
            onRun: _run,
          ),
          _SaveSection(
            controller: c,
            l10n: l10n,
            onRun: _run,
            onChanged: () => setState(() {}),
          ),
          _FeedingPromptSection(
            controller: c,
            l10n: l10n,
            onRun: _run,
            onChanged: () => setState(() {}),
          ),
          if (c.status != null) Text('Status: ${c.status}'),
          Text(
            'Incidents: ${c.book.forPet(c.selectedPetId ?? PetId('_')).length}',
          ),
        ],
      ),
    );
  }
}

class _PetButtons extends StatelessWidget {
  const _PetButtons({
    required this.controller,
    required this.l10n,
    required this.onRun,
  });

  final IncidentsController controller;
  final AppLocalizations l10n;
  final Future<void> Function(Future<void> Function()) onRun;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilledButton(
          onPressed: () => onRun(() => controller.ensurePet(archived: false)),
          child: Text(l10n.openActivePet),
        ),
        FilledButton(
          onPressed: () => onRun(() => controller.ensurePet(archived: true)),
          child: Text(l10n.openArchivedPet),
        ),
      ],
    );
  }
}

class _KindChips extends StatelessWidget {
  const _KindChips({
    required this.controller,
    required this.l10n,
    required this.onChanged,
  });

  final IncidentsController controller;
  final AppLocalizations l10n;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final kind in IncidentKindCode.values)
          ChoiceChip(
            label: Text(IncidentsController.kindLabel(l10n, kind)),
            selected: controller.selectedKind == kind,
            onSelected: (_) {
              controller.selectedKind = kind;
              onChanged();
            },
          ),
      ],
    );
  }
}

class _AdvancedSection extends StatelessWidget {
  const _AdvancedSection({
    required this.controller,
    required this.l10n,
    required this.onChanged,
    required this.onRun,
  });

  final IncidentsController controller;
  final AppLocalizations l10n;
  final VoidCallback onChanged;
  final Future<void> Function(Future<void> Function()) onRun;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () {
            controller.toggleAdvanced();
            onChanged();
          },
          child: Text(l10n.moreInfo),
        ),
        if (controller.advancedOpen) ...[
          DropdownButton<IncidentSeverity>(
            value: controller.selectedSeverity,
            hint: Text(l10n.incidentSeverityMild),
            items: [
              for (final s in IncidentSeverity.values)
                DropdownMenuItem(
                  value: s,
                  child: Text(switch (s) {
                    IncidentSeverity.mild => l10n.incidentSeverityMild,
                    IncidentSeverity.moderate => l10n.incidentSeverityModerate,
                    IncidentSeverity.severe => l10n.incidentSeveritySevere,
                  }),
                ),
            ],
            onChanged: (v) {
              controller.selectedSeverity = v;
              onChanged();
            },
          ),
          TextField(
            decoration: InputDecoration(labelText: l10n.durationMinutesLabel),
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                controller.durationMinutes = int.tryParse(v.trim()),
          ),
          TextField(
            decoration: InputDecoration(labelText: l10n.durationTextLabel),
            onChanged: (v) => controller.durationText = v,
          ),
          FilledButton(
            onPressed: () async {
              await onRun(controller.attachPhoto);
            },
            child: Text(l10n.attachPhotoMeta),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await confirmHouseholdFileDelete(context);
              if (!ok) return;
              await onRun(controller.deletePhoto);
            },
            child: const Text('Delete household file'),
          ),
        ],
      ],
    );
  }
}

class _SaveSection extends StatelessWidget {
  const _SaveSection({
    required this.controller,
    required this.l10n,
    required this.onRun,
    required this.onChanged,
  });

  final IncidentsController controller;
  final AppLocalizations l10n;
  final Future<void> Function(Future<void> Function()) onRun;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          title: Text(l10n.alsoSaveToSalud),
          value: controller.alsoSaveToSalud,
          onChanged: (v) {
            controller.alsoSaveToSalud = v ?? false;
            onChanged();
          },
        ),
        if (controller.selectedKind == IncidentKindCode.other)
          TextField(
            decoration: InputDecoration(labelText: l10n.otherNoteLabel),
            onChanged: (v) => controller.otherNote = v,
          ),
        FilledButton(
          onPressed: () => onRun(
            () => controller.quickSave(
              kindLabelForBridge: IncidentsController.kindLabel(
                l10n,
                controller.selectedKind,
              ),
            ),
          ),
          child: Text(l10n.quickSave),
        ),
      ],
    );
  }
}

class _FeedingPromptSection extends StatelessWidget {
  const _FeedingPromptSection({
    required this.controller,
    required this.l10n,
    required this.onRun,
    required this.onChanged,
  });

  final IncidentsController controller;
  final AppLocalizations l10n;
  final Future<void> Function(Future<void> Function()) onRun;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () => onRun(controller.markDidNotEatFeeding),
          child: Text(l10n.markDidNotEat),
        ),
        if (controller.feedingPromptVisible) ...[
          Text(l10n.feedingDidNotEatPrompt),
          FilledButton(
            onPressed: () => onRun(controller.acceptFeedingPrompt),
            child: Text(l10n.promptAccept),
          ),
          OutlinedButton(
            onPressed: () {
              controller.declineFeedingPrompt();
              onChanged();
            },
            child: Text(l10n.promptDecline),
          ),
        ],
      ],
    );
  }
}
