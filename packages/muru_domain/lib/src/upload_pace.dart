import 'value_objects.dart';

class UploadPaceExceededException implements Exception {
  UploadPaceExceededException([
    this.message = 'Upload pace exceeded; wait and retry',
  ]);
  final String message;
  @override
  String toString() => 'UploadPaceExceededException: $message';
}

/// Per-person upload pace. OS-FC-12=A / REQ-DOC-007
class UploadPaceBook {
  UploadPaceBook({
    required this.maxFiles,
    required this.window,
  }) {
    assert(maxFiles > 0, 'pre: maxFiles > 0');
  }

  final int maxFiles;
  final Duration window;
  final Map<String, List<DateTime>> _hits = {};
  static const int _maxUsers = 100000;
  static const int _maxHits = 10000;

  bool allow({required UserId userId, required DateTime now}) {
    _prune(userId, now);
    final hits = _hits[userId.value] ?? const <DateTime>[];
    return hits.length < maxFiles;
  }

  void record({required UserId userId, required DateTime now}) {
    assert(_hits.length < _maxUsers, 'pre: users bounded');
    _prune(userId, now);
    final hits = _hits.putIfAbsent(userId.value, () => <DateTime>[]);
    assert(hits.length < _maxHits, 'pre: hits bounded');
    hits.add(now.toUtc());
  }

  void releaseLast({required UserId userId}) {
    final hits = _hits[userId.value];
    if (hits == null || hits.isEmpty) return;
    hits.removeLast();
  }

  void releaseHit({required UserId userId, required DateTime hitAt}) {
    final hits = _hits[userId.value];
    if (hits == null || hits.isEmpty) return;
    hits.remove(hitAt.toUtc());
  }

  void assertAllowed({required UserId userId, required DateTime now}) {
    if (!allow(userId: userId, now: now)) {
      throw UploadPaceExceededException();
    }
  }

  void _prune(UserId userId, DateTime now) {
    final hits = _hits[userId.value];
    if (hits == null) return;
    final cutoff = now.toUtc().subtract(window);
    hits.removeWhere((t) => !t.isAfter(cutoff));
  }
}
