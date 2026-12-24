import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_mobile/household_file_delete_confirm.dart';
import 'package:muru_mobile/household_screen_files.dart';

/// Non-layout Primer producto controller. REQ-PET-002 / REQ-FEED-001 / REQ-CAL-001
class PrimerProductoController {
  PrimerProductoController({
    required this.repo,
    required this.calendarPush,
    required this.documentStore,
    this.householdFiles,
  });

  final CimientosRepository repo;
  final ExternalCalendarPushService calendarPush;
  final LocalDocumentStore documentStore;
  final HouseholdScreenFiles? householdFiles;

  String? status;
  List<int>? openedBytes;
  DocumentId? lastDocId;
  PetId? selectedPetId;
  CalendarEvent? lastPushedEvent;
  DocumentId? _pendingReplacePrevious;
  DocumentId? _pendingReplaceNext;

  Future<void> ensureHousehold() async {
    final existing = await repo.getHousehold(HouseholdId('h-pp'));
    if (existing != null) return;
    await repo.createHouseholdWithOwner(
      userId: UserId('u-pp'),
      email: EmailAddress('pp@muru.app'),
      householdId: HouseholdId('h-pp'),
      participantId: ParticipantId('p-pp'),
      passwordHash: CaregiverPasswordHasher().hash('demo-password'),
    );
  }

  Future<void> saveFullProfile({
    required String name,
    required String species,
  }) async {
    await ensureHousehold();
    final existing = await repo.getPetProfile(PetId('pet-pp'));
    final pet = PetProfile(
      id: PetId('pet-pp'),
      householdId: HouseholdId('h-pp'),
      species: SpeciesCode(species),
      name: name,
      physique: 'medium',
      ageLabel: '2y',
      personality: 'friendly',
      likes: 'treats',
      fears: 'storms',
      treatsToysFood: 'kibble',
      careInstructions: 'walk daily',
      medicalNotes: 'none',
      photo: existing?.photo ?? PhotoRef(''),
      archived: false,
      preferredWeightUnit: existing?.preferredWeightUnit ?? WeightUnit.kg,
    );
    await repo.upsertPetProfile(pet, writtenAt: DateTime.now().toUtc());
    selectedPetId = pet.id;
    status = 'profile-saved';
  }

  Future<void> addMorningSchedule() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    await repo.saveFeedingSchedule(
      FeedingSchedule(
        id: FeedingScheduleId('feed-morning'),
        petId: petId,
        label: 'morning',
        portion: PortionAmount(value: 50, unit: 'g'),
      ),
    );
    status = 'schedule-added';
  }

  Future<void> completeMorningFeeding({
    required FeedingOutcome outcome,
    String? note,
  }) async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    await repo.saveFeedingLog(
      FeedingLog(
        scheduleId: FeedingScheduleId('feed-morning'),
        petId: petId,
        outcome: outcome,
        completedBy: ParticipantId('p-pp'),
        at: DateTime.now().toUtc(),
        note: note,
      ),
    );
    status = 'feeding-${outcome.name}';
  }

  Future<void> addVetEventAndPush() async {
    await ensureHousehold();
    var event = CalendarEvent(
      id: CalendarEventId('cal-vet'),
      householdId: HouseholdId('h-pp'),
      petId: selectedPetId ?? PetId('pet-pp'),
      kind: EventKind.vet,
      title: 'Vet visit',
      startsAt: DateTime.utc(2026, 12, 25, 10),
      status: CalendarEventStatus.pending,
    );
    event = await calendarPush.pushCreateOrUpdate(event);
    await repo.saveCalendarEvent(event);
    lastPushedEvent = event;
    status = 'calendar-pushed';
  }

  Future<void> completeCalendarInApp() async {
    final book = CalendarBook();
    final event = lastPushedEvent;
    if (event == null) return;
    book.add(event);
    await calendarPush.completeInAppOnly(book, event.id);
    await repo.saveCalendarEvent(
      event.copyWith(status: CalendarEventStatus.done),
    );
    status = 'calendar-done';
  }

  Future<void> addMinimalSalud() async {
    final petId = selectedPetId ?? PetId('pet-pp');
    await repo.saveMedication(
      ActiveMedication(
        id: MedicationId('med-1'),
        petId: petId,
        name: 'Antibiotic',
        doseText: '1 tab',
      ),
    );
    await repo.saveVaccine(
      VaccineRecord(
        id: VaccineRecordId('vac-1'),
        petId: petId,
        name: 'Rabies',
        dueAt: DateTime.utc(2027, 6, 1),
      ),
    );
    status = 'salud-saved';
  }

  Future<void> addLocalDoc({required int sizeBytes}) async {
    assert(sizeBytes >= 0, 'pre: sizeBytes');
    final petId = selectedPetId ?? PetId('pet-pp');
    final profile = await repo.getPetProfile(petId);
    if (profile?.archived == true) {
      status = 'archived';
      return;
    }
    var id = DocumentId(
      'doc-$sizeBytes-${DateTime.now().microsecondsSinceEpoch}',
    );
    final bytes = List<int>.filled(sizeBytes < 4 ? 4 : sizeBytes, 1);
    bytes[0] = 0x25;
    bytes[1] = 0x50;
    bytes[2] = 0x44;
    bytes[3] = 0x46;
    final files = householdFiles;
    String? err;
    if (files != null) {
      err = await files.addDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.pdf,
        bytes: bytes,
        kind: LocalDocKind.petDocument,
      );
      id = files.lastAddedDocumentId ?? id;
      if (err != null && !householdFileWritePending(err)) {
        status = err;
        return;
      }
    }
    documentStore.add(
      LocalDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.pdf,
        path: FilePath('/docs/$sizeBytes.pdf'),
        size: StorageBytes(sizeBytes),
        kind: LocalDocKind.petDocument,
      ),
    );
    lastDocId = id;
    await _saveAddedDocumentMeta(petId, id);
    status = err ?? 'doc-saved';
    assert(status != null, 'post: doc-saved');
  }

  Future<void> _saveAddedDocumentMeta(PetId petId, DocumentId id) async {
    const max = 100000;
    var n = 0;
    for (final doc in documentStore.documentsFor(petId)) {
      if (n >= max) break;
      n++;
      if (doc.id != id) continue;
      await repo.saveLocalDocumentMeta(doc);
      return;
    }
  }

  /// REQ-DOC-001 / OS-1 / OS-7 — profile photo is a household file; replace deletes the previous one.
  Future<void> saveProfilePhoto() async {
    final petId = selectedPetId ?? PetId('pet-pp');
    final profile = await repo.getPetProfile(petId);
    if (profile == null) {
      status = 'need-pet';
      return;
    }
    if (profile.archived) {
      status = 'archived';
      return;
    }
    final previous = _previousProfilePhotoId(petId);
    await _storeProfilePhoto(profile, petId);
    await _replacePreviousPhoto(previous);
  }

  Future<void> completePendingPhotoReplace() async {
    final previous = _pendingReplacePrevious;
    final next = _pendingReplaceNext;
    if (previous == null || next == null) return;
    final files = householdFiles;
    if (files != null && files.isUploadPending(next)) return;
    if (files != null && !files.hasLocalCopy(next)) {
      _pendingReplacePrevious = null;
      _pendingReplaceNext = null;
      return;
    }
    final deleted = await _deleteReplacedProfilePhoto(previous);
    if (!deleted) return;
    _pendingReplacePrevious = null;
    _pendingReplaceNext = null;
  }

  Future<void> _replacePreviousPhoto(DocumentId? previous) async {
    if (previous == null) return;
    final next = lastDocId;
    final files = householdFiles;
    if (next != null && files != null && files.isUploadPending(next)) {
      _pendingReplacePrevious = previous;
      _pendingReplaceNext = next;
      return;
    }
    if (status == 'photo-saved') {
      final deleted = await _deleteReplacedProfilePhoto(previous);
      if (deleted) return;
    } else if (!_photoReplaceDeferred(status)) {
      return;
    }
    _pendingReplacePrevious = previous;
    _pendingReplaceNext = next;
  }

  bool _photoReplaceDeferred(String? value) {
    if (householdFileWritePending(value)) return true;
    return value != null && value.contains('Wait');
  }

  Future<void> _storeProfilePhoto(PetProfile profile, PetId petId) async {
    var id = DocumentId(
      'profile-${DateTime.now().microsecondsSinceEpoch}',
    );
    final bytes = <int>[0xFF, 0xD8, 0xFF, ...List<int>.filled(16, 1)];
    final files = householdFiles;
    String? err;
    if (files != null) {
      err = await files.addDocument(
        id: id,
        petId: petId,
        mimeType: MimeType.jpeg,
        bytes: bytes,
        kind: LocalDocKind.profilePhoto,
      );
      id = files.lastAddedDocumentId ?? id;
      if (files.isUploadPending(id)) {
        err ??= 'Upload pending; will retry';
      } else if (err != null && !_photoReplaceDeferred(err)) {
        status = err;
        return;
      }
    }
    final doc = LocalDocument(
      id: id,
      petId: petId,
      mimeType: MimeType.jpeg,
      path: FilePath('/cache/${id.value}'),
      size: StorageBytes(bytes.length),
      kind: LocalDocKind.profilePhoto,
    );
    documentStore.rememberStored(doc);
    await repo.saveLocalDocumentMeta(doc);
    await _bindProfilePhoto(profile, id);
    lastDocId = id;
    status = err ?? 'photo-saved';
  }

  Future<void> _bindProfilePhoto(PetProfile profile, DocumentId id) async {
    await repo.upsertPetProfile(
      PetProfile(
        id: profile.id,
        householdId: profile.householdId,
        species: profile.species,
        name: profile.name,
        physique: profile.physique,
        ageLabel: profile.ageLabel,
        personality: profile.personality,
        likes: profile.likes,
        fears: profile.fears,
        treatsToysFood: profile.treatsToysFood,
        careInstructions: profile.careInstructions,
        medicalNotes: profile.medicalNotes,
        photo: PhotoRef(''),
        archived: profile.archived,
        preferredWeightUnit: profile.preferredWeightUnit,
      ),
      writtenAt: DateTime.now().toUtc(),
    );
  }

  DocumentId? _previousProfilePhotoId(PetId petId) {
    const max = 100000;
    var n = 0;
    DocumentId? previous;
    for (final doc in documentStore.allLocalDocuments()) {
      if (n >= max) break;
      n++;
      if (doc.petId != petId || doc.kind != LocalDocKind.profilePhoto) {
        continue;
      }
      previous = doc.id;
    }
    return previous;
  }

  Future<bool> _deleteReplacedProfilePhoto(DocumentId previous) async {
    final files = householdFiles;
    if (files != null) {
      final err = await files.deleteDocument(previous);
      if (err != null && !householdFileWritePending(err)) {
        return false;
      }
      if (err != null && householdFileWritePending(err)) {
        documentStore.delete(previous);
        return false;
      }
    }
    documentStore.delete(previous);
    await repo.deleteLocalDocumentMeta(previous);
    return true;
  }

  Future<void> openHouseholdFile() async {
    final id = lastDocId ?? DocumentId('doc-20');
    final petId = selectedPetId ?? PetId('pet-pp');
    final files = householdFiles;
    if (files == null) {
      status = 'doc-open-local';
      return;
    }
    openedBytes = await files.openDocument(
      id: id,
      petId: petId,
      mimeType: MimeType.pdf,
      kind: LocalDocKind.petDocument,
    );
    status = openedBytes == null ? 'doc-open-failed' : 'doc-opened';
  }

  /// REQ-DOC-005 / OS-7 — confirmed delete removes the household file
  Future<void> deleteHouseholdFile() async {
    final id = lastDocId;
    if (id == null) {
      status = 'need-doc';
      return;
    }
    assert(id.value.isNotEmpty, 'pre: id');
    final petId = selectedPetId ?? PetId('pet-pp');
    final profile = await repo.getPetProfile(petId);
    if (profile?.archived == true) {
      status = 'archived';
      return;
    }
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
    }
    lastDocId = null;
    status = err ?? 'doc-deleted';
    assert(lastDocId == null, 'post: deleted');
  }

  Future<void> restoreListedDocumentMeta() async {
    const max = 100000;
    var n = 0;
    for (final doc in documentStore.allLocalDocuments()) {
      if (n >= max) break;
      n++;
      final existing = await repo.documentsFor(doc.petId);
      var found = false;
      const innerMax = 100000;
      var i = 0;
      for (final row in existing) {
        if (i >= innerMax) break;
        i++;
        if (row.id == doc.id) found = true;
      }
      if (found) continue;
      await repo.saveLocalDocumentMeta(doc);
      lastDocId ??= doc.id;
    }
  }

  Future<void> archiveExcessKeeping(
    List<PetId> keep, {
    required int maxActive,
  }) async {
    await ensureHousehold();
    if (keep.isEmpty) {
      status = 'archive-noop';
      return;
    }
    final roster = PetRoster(
      householdId: HouseholdId('h-pp'),
      maxActivePets: maxActive > 0 ? maxActive : 1,
    );
    final skeletons = await repo.petsFor(HouseholdId('h-pp'));
    await _seedArchiveRoster(roster, skeletons);
    if (roster.activeCount == 0 && skeletons.isEmpty) {
      status = 'archive-noop';
      return;
    }
    if (!_keepIdsKnown(skeletons, keep)) {
      status = 'archive-invalid-keep';
      return;
    }
    await _applyArchiveKeep(roster, keep, skeletons, maxActive);
  }

  Future<void> _seedArchiveRoster(
    PetRoster roster,
    List<PetRecord> skeletons,
  ) async {
    const max = 1000;
    var n = 0;
    for (final skeleton in skeletons) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      final profile = await repo.getPetProfile(skeleton.id);
      if (profile != null) {
        roster.seedExisting(profile);
      }
    }
  }

  bool _keepIdsKnown(List<PetRecord> skeletons, List<PetId> keep) {
    final known = <String>{};
    const max = 1000;
    var n = 0;
    for (final skeleton in skeletons) {
      if (n >= max) break;
      n++;
      known.add(skeleton.id.value);
    }
    n = 0;
    for (final id in keep) {
      if (n >= max) break;
      n++;
      if (!known.contains(id.value)) return false;
    }
    return true;
  }

  Future<void> _applyArchiveKeep(
    PetRoster roster,
    List<PetId> keep,
    List<PetRecord> skeletons,
    int maxActive,
  ) async {
    final useCase = PlanDowngradeArchiveUseCase(roster: roster);
    try {
      useCase.run(
        keepActive: keep,
        newMaxActivePets: maxActive,
        actor: ParticipantId('p-pp'),
      );
      await _unarchiveKept(keep);
      await _archiveUnkept(skeletons, keep);
      status = 'archive-applied';
    } on PetQuotaExceededException {
      status = 'archive-quota-error';
    } on ArgumentError {
      status = 'archive-invalid-keep';
    }
  }

  Future<void> _unarchiveKept(List<PetId> keep) async {
    const max = 1000;
    var n = 0;
    for (final id in keep) {
      if (n >= max) break;
      n++;
      await repo.setPetArchived(id, archived: false);
    }
  }

  Future<void> _archiveUnkept(List<PetRecord> skeletons, List<PetId> keep) async {
    const max = 1000;
    var n = 0;
    for (final skeleton in skeletons) {
      if (n >= max) break;
      n++;
      if (!_keepContains(keep, skeleton.id)) {
        await repo.setPetArchived(skeleton.id, archived: true);
      }
    }
  }

  bool _keepContains(List<PetId> keep, PetId id) {
    const max = 1000;
    var n = 0;
    for (final item in keep) {
      if (n >= max) break;
      n++;
      if (item.value == id.value) return true;
    }
    return false;
  }
}

class PrimerProductoHome extends StatefulWidget {
  const PrimerProductoHome({super.key, required this.controller});

  final PrimerProductoController controller;

  @override
  State<PrimerProductoHome> createState() => _PrimerProductoHomeState();
}

class _PrimerProductoHomeState extends State<PrimerProductoHome> {
  final _name = TextEditingController(text: 'Michi');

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
    await widget.controller.restoreListedDocumentMeta();
    await widget.controller.completePendingPhotoReplace();
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    await action();
    await _refreshListed();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.appTitlePrimerProducto ??
              'Müru · Primer producto',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Pet name'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () =>
                _run(() => c.saveFullProfile(name: _name.text, species: 'cat')),
            child: const Text('Save profile'),
          ),
          FilledButton(
            onPressed: () => _run(c.addMorningSchedule),
            child: const Text('Add morning feeding'),
          ),
          FilledButton(
            onPressed: () => _run(
              () => c.completeMorningFeeding(outcome: FeedingOutcome.ateAll),
            ),
            child: const Text('Mark ate all'),
          ),
          FilledButton(
            onPressed: () => _run(c.addVetEventAndPush),
            child: const Text('Add vet + push calendars'),
          ),
          FilledButton(
            onPressed: () => _run(c.completeCalendarInApp),
            child: const Text('Complete calendar in-app'),
          ),
          FilledButton(
            onPressed: () => _run(c.addMinimalSalud),
            child: const Text('Save minimal Salud'),
          ),
          if (c.status != null) Text('Status: ${c.status}'),
          if (c.lastPushedEvent?.externalGoogleId != null)
            Text('Google id: ${c.lastPushedEvent!.externalGoogleId}'),
          ..._householdFileActions(c),
        ],
      ),
    );
  }

  List<Widget> _householdFileActions(PrimerProductoController c) {
    return [
      FilledButton(
        onPressed: () => _run(c.saveProfilePhoto),
        child: const Text('Save profile photo'),
      ),
      FilledButton(
        onPressed: () => _run(() => c.addLocalDoc(sizeBytes: 20)),
        child: const Text('Add local PDF'),
      ),
      FilledButton(
        onPressed: () => _run(c.openHouseholdFile),
        child: const Text('Open household file'),
      ),
      FilledButton(
        onPressed: () => _run(() async {
          final ok = await confirmHouseholdFileDelete(context);
          if (!ok) return;
          await c.deleteHouseholdFile();
        }),
        child: const Text('Delete household file'),
      ),
    ];
  }
}
