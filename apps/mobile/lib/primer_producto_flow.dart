import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';

/// Non-layout Primer producto controller. REQ-PET-002 / REQ-FEED-001 / REQ-CAL-001
class PrimerProductoController {
  PrimerProductoController({
    required this.repo,
    required this.calendarPush,
    required this.documentStore,
  });

  final CimientosRepository repo;
  final ExternalCalendarPushService calendarPush;
  final LocalDocumentStore documentStore;

  String? status;
  PetId? selectedPetId;
  CalendarEvent? lastPushedEvent;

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
      photo: PhotoRef('/photos/pet-pp.jpg'),
      archived: false,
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
    final petId = selectedPetId ?? PetId('pet-pp');
    documentStore.add(
      LocalDocument(
        id: DocumentId('doc-$sizeBytes'),
        petId: petId,
        mimeType: MimeType.pdf,
        path: FilePath('/docs/$sizeBytes.pdf'),
        size: StorageBytes(sizeBytes),
        kind: LocalDocKind.petDocument,
      ),
    );
    await repo.saveLocalDocumentMeta(documentStore.documentsFor(petId).last);
    status = 'doc-saved';
  }

  Future<void> archiveExcessKeeping(List<PetId> keep, {required int maxActive}) async {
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
    for (final skeleton in skeletons) {
      final profile = await repo.getPetProfile(skeleton.id);
      if (profile != null) {
        roster.seedExisting(profile);
      }
    }
    if (roster.activeCount == 0 && skeletons.isEmpty) {
      status = 'archive-noop';
      return;
    }
    final useCase = PlanDowngradeArchiveUseCase(roster: roster);
    final known = {for (final s in skeletons) s.id.value};
    if (keep.any((id) => !known.contains(id.value))) {
      status = 'archive-invalid-keep';
      return;
    }
    try {
      useCase.run(
        keepActive: keep,
        newMaxActivePets: maxActive,
        actor: ParticipantId('p-pp'),
      );
      for (final id in keep) {
        await repo.setPetArchived(id, archived: false);
      }
      for (final skeleton in skeletons) {
        if (!keep.any((k) => k.value == skeleton.id.value)) {
          await repo.setPetArchived(skeleton.id, archived: true);
        }
      }
      status = 'archive-applied';
    } on PetQuotaExceededException {
      status = 'archive-quota-error';
    } on ArgumentError {
      status = 'archive-invalid-keep';
    }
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
  void dispose() {
    _name.dispose();
    super.dispose();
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
            onPressed: () => _run(
              () => c.saveFullProfile(name: _name.text, species: 'cat'),
            ),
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
          FilledButton(
            onPressed: () => _run(() => c.addLocalDoc(sizeBytes: 20)),
            child: const Text('Add local PDF'),
          ),
          if (c.status != null) Text('Status: ${c.status}'),
          if (c.lastPushedEvent?.externalGoogleId != null)
            Text('Google id: ${c.lastPushedEvent!.externalGoogleId}'),
        ],
      ),
    );
  }
}
