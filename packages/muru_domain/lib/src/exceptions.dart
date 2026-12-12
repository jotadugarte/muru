class AlreadyInHouseholdException implements Exception {
  AlreadyInHouseholdException([this.message = 'User already in a household']);
  final String message;
  @override
  String toString() => 'AlreadyInHouseholdException: $message';
}

class LastOwnerException implements Exception {
  LastOwnerException([this.message = 'Cannot remove the last owner']);
  final String message;
  @override
  String toString() => 'LastOwnerException: $message';
}

class SeatQuotaExceededException implements Exception {
  SeatQuotaExceededException([this.message = 'Seat quota exceeded']);
  final String message;
  @override
  String toString() => 'SeatQuotaExceededException: $message';
}

class PetQuotaExceededException implements Exception {
  PetQuotaExceededException([this.message = 'Active pet quota exceeded']);
  final String message;
  @override
  String toString() => 'PetQuotaExceededException: $message';
}

class FeedingPetMismatchException implements Exception {
  FeedingPetMismatchException([
    this.message = 'Feeding schedule does not belong to this pet',
  ]);
  final String message;
  @override
  String toString() => 'FeedingPetMismatchException: $message';
}

class SaludGuardrailException implements Exception {
  SaludGuardrailException([this.message = 'Salud guardrail violation']);
  final String message;
  @override
  String toString() => 'SaludGuardrailException: $message';
}

class StorageLimitExceededException implements Exception {
  StorageLimitExceededException([
    this.message = 'Local storage plan limit exceeded',
  ]);
  final String message;
  @override
  String toString() => 'StorageLimitExceededException: $message';
}

class ArchivedPetSaludWriteException implements Exception {
  ArchivedPetSaludWriteException([
    this.message = 'Archived pets are Salud read-only until restore',
  ]);
  final String message;
  @override
  String toString() => 'ArchivedPetSaludWriteException: $message';
}
