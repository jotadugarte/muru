class ForbiddenException implements Exception {
  ForbiddenException([this.message = 'Forbidden']);
  final String message;
  @override
  String toString() => 'ForbiddenException: $message';
}
