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
