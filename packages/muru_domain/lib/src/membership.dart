import 'exceptions.dart';
import 'value_objects.dart';

/// Tracks User → Household (at most one). REQ-USR-001
class MembershipRegistry {
  final Map<String, String> _userToHousehold = {};

  static const int _maxUsers = 100000;

  void join(UserId userId, HouseholdId householdId, MemberRole role) {
    assert(_userToHousehold.length < _maxUsers, 'pre: registry bounded');
    final existing = _userToHousehold[userId.value];
    if (existing != null && existing != householdId.value) {
      throw AlreadyInHouseholdException();
    }
    _userToHousehold[userId.value] = householdId.value;
    assert(_userToHousehold.containsKey(userId.value), 'post: joined');
  }

  HouseholdId? householdOf(UserId userId) {
    final id = _userToHousehold[userId.value];
    return id == null ? null : HouseholdId(id);
  }
}

class SeatQuota {
  SeatQuota({required this.maxSeats}) {
    if (maxSeats < 1) throw ArgumentError('maxSeats must be >= 1');
  }
  final int maxSeats;

  /// Owner consumes the first seat. REQ-PAR-001 / REQ-HOG-001
  int usedAfterAddingOwner() => 1;

  bool canAddMember({required int currentMembers}) {
    assert(currentMembers >= 0, 'pre: currentMembers >= 0');
    return currentMembers < maxSeats;
  }
}

class Participant {
  Participant({
    required this.id,
    required this.userId,
    required this.role,
  });
  final ParticipantId id;
  final UserId userId;
  final MemberRole role;
}

class HouseholdAggregate {
  HouseholdAggregate({required this.id, required List<Participant> members})
      : _members = List<Participant>.from(members) {
    if (_members.isEmpty) {
      throw ArgumentError('Household must have at least one participant');
    }
  }

  final HouseholdId id;
  final List<Participant> _members;
  static const int _maxMembers = 1000;

  List<Participant> get members => List.unmodifiable(_members);

  void removeParticipant(ParticipantId participantId) {
    assert(_members.length <= _maxMembers, 'pre: members bounded');
    final owners = _members.where((m) => m.role == MemberRole.owner).length;
    final target = _members.cast<Participant?>().firstWhere(
          (m) => m!.id == participantId,
          orElse: () => null,
        );
    if (target == null) {
      throw ArgumentError('Participant not found');
    }
    if (target.role == MemberRole.owner && owners <= 1) {
      throw LastOwnerException();
    }
    _members.removeWhere((m) => m.id == participantId);
    assert(!_members.any((m) => m.id == participantId), 'post: removed');
  }
}
