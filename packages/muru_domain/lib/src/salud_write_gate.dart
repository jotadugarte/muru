import 'exceptions.dart';
import 'pet_profile.dart';
import 'value_objects.dart';

/// FC-S1=B / FC-S2=A / REQ-SAL-008 — archive read-only; any Participante may write.
class SaludWriteGate {
  SaludWriteGate({required this.roster});
  final PetRoster roster;

  void assertWritable({
    required PetId petId,
    required ParticipantId actor,
  }) {
    assert(actor.value.isNotEmpty, 'pre: actor Participante');
    if (roster.isArchived(petId)) {
      throw ArchivedPetSaludWriteException();
    }
  }

  bool canRead({required PetId petId}) {
    assert(roster.contains(petId), 'pre: pet known');
    return true;
  }
}
