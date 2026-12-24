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

class FileTooLargeException implements Exception {
  FileTooLargeException([this.message = 'File exceeds plan max size']);
  final String message;
  @override
  String toString() => 'FileTooLargeException: $message';
}

class UnsupportedDocumentTypeException implements Exception {
  UnsupportedDocumentTypeException([
    this.message = 'File type is not allowed',
  ]);
  final String message;
  @override
  String toString() => 'UnsupportedDocumentTypeException: $message';
}

class HeicConversionFailedException implements Exception {
  HeicConversionFailedException([
    this.message = 'Could not convert HEIC to JPG',
  ]);
  final String message;
  @override
  String toString() => 'HeicConversionFailedException: $message';
}

class HouseholdFileDecryptException implements Exception {
  HouseholdFileDecryptException([
    this.message = 'Household file could not be decrypted',
  ]);
  final String message;
  @override
  String toString() => 'HouseholdFileDecryptException: $message';
}

class HouseholdFileAccessDeniedException implements Exception {
  HouseholdFileAccessDeniedException([
    this.message = 'Household file access denied',
  ]);
  final String message;
  @override
  String toString() => 'HouseholdFileAccessDeniedException: $message';
}

class ArchivedPetDocumentWriteException implements Exception {
  ArchivedPetDocumentWriteException([
    this.message = 'Archived pets are document read-only until restore',
  ]);
  final String message;
  @override
  String toString() => 'ArchivedPetDocumentWriteException: $message';
}

class ArchivedPetSaludWriteException implements Exception {
  ArchivedPetSaludWriteException([
    this.message = 'Archived pets are Salud read-only until restore',
  ]);
  final String message;
  @override
  String toString() => 'ArchivedPetSaludWriteException: $message';
}

class CareTaskPetMismatchException implements Exception {
  CareTaskPetMismatchException([
    this.message = 'CareTask does not belong to this pet',
  ]);
  final String message;
  @override
  String toString() => 'CareTaskPetMismatchException: $message';
}

class ArchivedPetHogarWriteException implements Exception {
  ArchivedPetHogarWriteException([
    this.message = 'Archived pets are Hogar write-read-only until restore',
  ]);
  final String message;
  @override
  String toString() => 'ArchivedPetHogarWriteException: $message';
}

class ExpenseShareSumException implements Exception {
  ExpenseShareSumException([
    this.message = 'Expense shares must sum to principal',
  ]);
  final String message;
  @override
  String toString() => 'ExpenseShareSumException: $message';
}

class HouseholdCurrencyRequiredException implements Exception {
  HouseholdCurrencyRequiredException([
    this.message = 'Household currency must be set before first expense',
  ]);
  final String message;
  @override
  String toString() => 'HouseholdCurrencyRequiredException: $message';
}

class ExpenseCurrencyMismatchException implements Exception {
  ExpenseCurrencyMismatchException([
    this.message = 'Expense currency must match household currency',
  ]);
  final String message;
  @override
  String toString() => 'ExpenseCurrencyMismatchException: $message';
}
