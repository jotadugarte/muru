import 'dart:math';

import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';

import 'caregiver_password.dart';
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

  /// Issues invite after loading actor role + seat headroom from the store. REQ-INV-001
  Future<IssuedInvite> issue({
    required HouseholdId householdId,
    required UserId actor,
    required String inviteeContact,
    required String inviteePhone,
  }) async {
    assert(_issued < _maxIssue, 'pre: issue bound');
    final role = await repo.roleInHousehold(actor, householdId);
    if (role != MemberRole.owner) {
      throw ForbiddenException('Only owner can invite');
    }
    final currentMembers = await repo.memberCount(householdId);
    final maxSeats = await repo.maxSeatsFromCache();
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
    // D3-8=A / D3-FC-4=A: canonical invite opens household web; copy says browser.
    final webLink =
        'https://household.muru.app/invite?token=${token.value}';
    await email.sendMagicLink(
      to: inviteeContact,
      token: 'Open in browser: $webLink',
    );
    await sms.sendMagicLink(
      to: inviteePhone,
      token: 'Open in browser: $webLink',
    );
    _issued += 1;
    assert(_issued > 0, 'post: issued');
    return IssuedInvite(invite: invite, magicLinkToken: token, code: code);
  }

  /// Maps launch URL token (`ml-CODE` or bare code) to [InviteCode]. REQ-INV-001 / D3-8=A
  static InviteCode codeFromLaunchToken(String token) {
    final trimmed = token.trim();
    if (trimmed.startsWith('ml-')) {
      return InviteCode(trimmed.substring(3));
    }
    return InviteCode(trimmed);
  }

  /// Accept invite; [password] required for caregiver account (REQ-AUTH-002).
  Future<void> accept({
    required InviteCode code,
    required UserId userId,
    required EmailAddress email,
    required ParticipantId participantId,
    required String password,
  }) async {
    if (password.length < CaregiverPasswordHasher.minPasswordLength) {
      throw ArgumentError(
        'password must be at least ${CaregiverPasswordHasher.minPasswordLength} characters',
      );
    }
    final existing = await repo.householdForUser(userId);
    if (existing != null) {
      throw AlreadyInHouseholdException();
    }
    if (registry.householdOf(userId) != null) {
      throw AlreadyInHouseholdException();
    }
    final invite = await repo.findInviteByCode(code);
    if (invite == null) {
      throw StateError('invite not found or already used');
    }
    final currentMembers = await repo.memberCount(invite.householdId);
    final maxSeats = await repo.maxSeatsFromCache();
    if (!SeatQuota(maxSeats: maxSeats).canAddMember(currentMembers: currentMembers)) {
      throw SeatQuotaExceededException();
    }
    await repo.addMember(
      participantId: participantId,
      householdId: invite.householdId,
      userId: userId,
      email: email,
      role: MemberRole.member,
    );
    final hasher = CaregiverPasswordHasher();
    await repo.setUserPassword(
      userId: userId,
      email: email,
      passwordHash: hasher.hash(password),
    );
    await repo.deleteInvite(code);
    registry.join(userId, invite.householdId, MemberRole.member);
  }

  String _code() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    final buf = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buf.write(alphabet[rand.nextInt(alphabet.length)]);
    }
    return buf.toString();
  }
}
