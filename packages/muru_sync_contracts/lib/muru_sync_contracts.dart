/// Sync contracts (expanded in later steps).
library;

class RevisionToken {
  RevisionToken(this.value) : assert(value >= 0, 'pre: revision >= 0');
  final int value;
}

class LwwDecision {
  const LwwDecision({required this.winnerIsIncoming});
  final bool winnerIsIncoming;

  static LwwDecision choose({
    required DateTime incomingWrittenAt,
    required DateTime existingWrittenAt,
  }) {
    final win = !incomingWrittenAt.isBefore(existingWrittenAt);
    return LwwDecision(winnerIsIncoming: win);
  }
}
