import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_auth/muru_auth.dart';

/// Non-layout CareTask controller. REQ-CARE-001/002
class CareTasksController {
  CareTasksController({
    required this.repo,
    required this.roster,
    required this.actor,
  });

  final CimientosRepository repo;
  final PetRoster roster;
  final ParticipantId actor;
  final CareTaskBook book = CareTaskBook();

  String? status;
  PetId? selectedPetId;

  CareTaskWriteGate get _gate => CareTaskWriteGate(roster: roster);

  Future<void> ensurePet({required bool archived}) async {
    final existing = await repo.getHousehold(HouseholdId('h-care'));
    if (existing == null) {
      await repo.createHouseholdWithOwner(
        userId: UserId('u-care'),
        email: EmailAddress('care@muru.app'),
        householdId: HouseholdId('h-care'),
        participantId: ParticipantId('p-care'),
      passwordHash: CaregiverPasswordHasher().hash('demo-password'),
    );
    }
    final pet = PetProfile(
      id: PetId('pet-care'),
      householdId: HouseholdId('h-care'),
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
      }
    } else {
      roster.addActive(pet.copyWith(archived: false));
      if (archived) {
        roster.archive(petId: pet.id, actor: actor);
      }
    }
    await repo.upsertPetProfile(
      pet.copyWith(archived: roster.isArchived(pet.id)),
      writtenAt: DateTime.utc(2026, 1, 1),
    );
    selectedPetId = pet.id;
    status = archived ? 'pet-archived' : 'pet-ready';
  }

  Future<void> createAndComplete() async {
    final petId = selectedPetId;
    if (petId == null) {
      status = 'need-pet';
      return;
    }
    try {
      _gate.assertWritable(petId: petId, actor: actor);
    } on ArchivedPetHogarWriteException {
      status = 'care-readonly';
      return;
    }
    final task = CareTask(
      id: CareTaskId('task-${book.forPet(petId).length + 1}'),
      petId: petId,
      title: 'Brush',
    );
    book.add(task);
    await repo.saveCareTask(task, writtenAt: DateTime.utc(2026, 12, 12));
    book.complete(
      taskId: task.id,
      petId: petId,
      completedBy: actor,
      at: DateTime.utc(2026, 12, 12, 12),
    );
    final completion = book.latestCompletion(task.id)!;
    await repo.saveCareTaskCompletion(
      completion,
      writtenAt: DateTime.utc(2026, 12, 12, 12),
    );
    status = 'care-completed';
  }
}

class CareTasksHome extends StatelessWidget {
  const CareTasksHome({super.key, required this.controller});
  final CareTasksController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitleCareTasks)),
      body: ListView(
        children: [
          Text(l10n.antiDiagnosisCopy),
          FilledButton(
            onPressed: () async {
              await controller.ensurePet(archived: false);
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.openActivePet),
          ),
          FilledButton(
            onPressed: () async {
              await controller.ensurePet(archived: true);
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.openArchivedPet),
          ),
          FilledButton(
            onPressed: () async {
              await controller.createAndComplete();
              (context as Element).markNeedsBuild();
            },
            child: Text(l10n.completeCareTask),
          ),
          if (controller.status != null) Text(controller.status!),
        ],
      ),
    );
  }
}
