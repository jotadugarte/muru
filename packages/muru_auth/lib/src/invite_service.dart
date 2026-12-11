import 'dart:math';

import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';

import 'delivery.dart';
import 'exceptions.dart';

class IssuedInvite {
  IssuedInvite({
    required this.invite,
    required this.magicLinkToken,
    required this.code,
  });
  final Invite invite;
  final MagicLinkToken magicLinkToken;
  final InviteCode code;
}

/// REQ-INV-001 / C5=A+C / C6=A
class InviteService {
  InviteService({
    required this.repo,
    required this.email,
    required this.sms,
    MembershipRegistry? registry,
  }) : registry = registry ?? MembershipRegistry();

  final CimientosRepository repo;
  final EmailDelivery email;
  final SmsDelivery sms;
  final MembershipRegistry registry;
  static const int _maxIssue = 10000;
  int _issued = 0;

  Future<IssuedInvite> issue({
    required HouseholdId householdId,
    required UserId actor,
    required MemberRole actorRole,
    required String inviteeContact,
    required String inviteePhone,
    required int maxSeats,
    required int currentMembers,
  }) async {
    assert(_issued < _maxIssue, 'pre: issue bound');
    if (actorRole != MemberRole.owner) {
      throw ForbiddenException('Only owner can invite');
    }
    final seats = SeatQuota(maxSeats: maxSeats);
    if (!seats.canAddMember(currentMembers: currentMembers)) {
      throw SeatQuotaExceededException();
    }
    final code = InviteCode(_code());
    final token = MagicLinkToken('ml-${code.value}');
    final invite = Invite(
      id: InviteId('inv-${code.value}'),
      householdId: householdId,
      code: code,
    );
    await repo.saveInvite(invite);
    await email.sendMagicLink(to: inviteeContact, token: token.value);
    await sms.sendMagicLink(to: inviteePhone, token: token.value);
    _issued += 1;
    return IssuedInvite(invite: invite, magicLinkToken: token, code: code);
  }

  Future<void> accept({
    required InviteCode code,
    required UserId userId,
    required EmailAddress email,
    required ParticipantId participantId,
  }) async {
    final existing = await repo.householdForUser(userId);
    if (existing != null) {
      throw AlreadyInHouseholdException();
    }
    // also enforce registry if previously joined in-memory
    if (registry.householdOf(userId) != null) {
      throw AlreadyInHouseholdException();
    }
    final invite = await repo.findInviteByCode(code);
    if (invite == null) {
      throw StateError('invite not found');
    }
    await repo.addMember(
      participantId: participantId,
      householdId: invite.householdId,
      userId: userId,
      email: email,
      role: MemberRole.member,
    );
    registry.join(userId, invite.householdId, MemberRole.member);
  }

  String _code() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    final buf = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buf.write(alphabet[rand.nextInt(alphabet.length)]);
    }
    return buf.toString();
  }
}
