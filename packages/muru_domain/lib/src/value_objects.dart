enum MemberRole { owner, member }

enum PlanTier { free, family, familyAi, familyPlus }

class HouseholdId {
  HouseholdId(this.value) {
    ArgumentError.checkNotNull(value, 'value');
    if (value.trim().isEmpty) {
      throw ArgumentError('HouseholdId must be non-empty');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) => other is HouseholdId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class UserId {
  UserId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('UserId must be non-empty');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is UserId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class EmailAddress {
  EmailAddress(String raw) : value = raw.trim() {
    if (value.isEmpty) throw ArgumentError('EmailAddress must be non-empty');
  }
  final String value;

  /// Canonical form for lookups and persistence. REQ-AUTH-002
  String get normalized => value.toLowerCase();
}

class ParticipantId {
  ParticipantId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ParticipantId must be non-empty');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is ParticipantId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class PetId {
  PetId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('PetId must be non-empty');
  }
  final String value;
  @override
  bool operator ==(Object other) => other is PetId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class InviteId {
  InviteId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('InviteId must be non-empty');
  }
  final String value;
}

class InviteCode {
  InviteCode(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('InviteCode must be non-empty');
  }
  final String value;
}

class SpeciesCode {
  SpeciesCode(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('SpeciesCode must be non-empty');
  }
  final String value;
}


class MagicLinkToken {
  MagicLinkToken(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('MagicLinkToken must be non-empty');
  }
  final String value;
}

class TreatmentPlanId {
  TreatmentPlanId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('TreatmentPlanId required');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is TreatmentPlanId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Ops catalog operator identity (not household User). REQ-ADMIN-001
class AdminUserId {
  AdminUserId(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('AdminUserId must be non-empty');
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is AdminUserId && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Stored caregiver credential (salt$hash). Never holds raw password. REQ-AUTH-002
class PasswordHash {
  PasswordHash(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('PasswordHash must be non-empty');
    if (!value.contains(r'$')) {
      throw ArgumentError('PasswordHash must be salted wire form');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) => other is PasswordHash && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Single-use caregiver password reset token. REQ-AUTH-003
class PasswordResetToken {
  PasswordResetToken(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('PasswordResetToken must be non-empty');
    }
  }
  final String value;
  @override
  bool operator ==(Object other) =>
      other is PasswordResetToken && other.value == value;
  @override
  int get hashCode => value.hashCode;
}
