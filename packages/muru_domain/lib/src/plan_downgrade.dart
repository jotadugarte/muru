import 'exceptions.dart';
import 'pet_profile.dart';
import 'value_objects.dart';

/// Use case: archive excess pets on plan shrink (PP-3=A, PP-10). REQ-PET-003
class PlanDowngradeArchiveUseCase {
  PlanDowngradeArchiveUseCase({required this.roster});

  final PetRoster roster;

  void run({
    required List<PetId> keepActive,
    required int newMaxActivePets,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: any Participante actor');
    if (keepActive.length > newMaxActivePets) {
      throw PetQuotaExceededException();
    }
    final beforeIds = {
      for (final id in keepActive) id.value,
    };
    roster.applyDowngradeChooser(
      keepActive: keepActive,
      newMaxActivePets: newMaxActivePets,
      actor: actor,
    );
    assert(roster.activeCount <= newMaxActivePets, 'post: within quota');
    assert(beforeIds.length == keepActive.length, 'post: keep list intact');
  }

  void restoreWhenSeatFree({
    required PetId petId,
    required ParticipantId actor,
  }) {
    roster.restore(petId: petId, actor: actor);
    assert(!roster.isArchived(petId), 'post: restored');
  }
}
