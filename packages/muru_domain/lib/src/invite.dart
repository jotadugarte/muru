import 'exceptions.dart';
import 'membership.dart';
import 'value_objects.dart';

class Invite {
  Invite({
    required this.id,
    required this.householdId,
    required this.code,
  });

  final InviteId id;
  final HouseholdId householdId;
  final InviteCode code;

  /// Accept invite into [householdId] if user has no household. REQ-INV-001
  void accept({
    required UserId userId,
    required MembershipRegistry registry,
  }) {
    final existing = registry.householdOf(userId);
    if (existing != null) {
      throw AlreadyInHouseholdException();
    }
    registry.join(userId, householdId, MemberRole.member);
    assert(registry.householdOf(userId)?.value == householdId.value, 'post: joined');
  }
}
