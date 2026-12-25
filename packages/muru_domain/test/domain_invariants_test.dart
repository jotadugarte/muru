import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-HOG-001, REQ-USR-001, REQ-PAR-001, REQ-INV-001, REQ-PLAN-001
void main() {
  group('value objects', () {
    test('[REQ-HOG-001] constructs branded ids and email', () {
      expect(HouseholdId('h1').value, 'h1');
      expect(UserId('u1').value, 'u1');
      expect(EmailAddress('a@b.co').value, 'a@b.co');
      expect(ParticipantId('p1').value, 'p1');
      expect(PetId('pet1').value, 'pet1');
      expect(InviteCode('ABCD').value, 'ABCD');
      expect(PlanTier.free.name, isNotEmpty);
      expect(MemberRole.owner, isNot(MemberRole.member));
    });

    test('[REQ-HOG-001] rejects blank email', () {
      expect(() => EmailAddress(''), throwsA(isA<ArgumentError>()));
    });
  });

  group('household membership invariants', () {
    test('one user maps to at most one household [REQ-USR-001]', () {
      final registry = MembershipRegistry();
      final u = UserId('u1');
      registry.join(u, HouseholdId('h1'), MemberRole.owner);
      expect(
        () => registry.join(u, HouseholdId('h2'), MemberRole.member),
        throwsA(isA<AlreadyInHouseholdException>()),
      );
    });

    test('seat quota includes owner [REQ-PAR-001][REQ-HOG-001]', () {
      final seats = SeatQuota(maxSeats: 2);
      expect(seats.usedAfterAddingOwner(), 1);
      expect(seats.canAddMember(currentMembers: 1), isTrue);
      expect(seats.canAddMember(currentMembers: 2), isFalse);
    });

    test('cannot remove last owner [REQ-PAR-001]', () {
      final household = HouseholdAggregate(
        id: HouseholdId('h1'),
        members: [
          Participant(
            id: ParticipantId('p1'),
            userId: UserId('u1'),
            role: MemberRole.owner,
          ),
        ],
      );
      expect(
        () => household.removeParticipant(ParticipantId('p1')),
        throwsA(isA<LastOwnerException>()),
      );
    });

    test('invite accept blocked if already in a household [REQ-INV-001]', () {
      final registry = MembershipRegistry();
      registry.join(UserId('u2'), HouseholdId('h1'), MemberRole.member);
      final invite = Invite(
        id: InviteId('i1'),
        householdId: HouseholdId('h2'),
        code: InviteCode('CODE1'),
      );
      expect(
        () => invite.accept(
          userId: UserId('u2'),
          registry: registry,
        ),
        throwsA(isA<AlreadyInHouseholdException>()),
      );
    });
  });
}
