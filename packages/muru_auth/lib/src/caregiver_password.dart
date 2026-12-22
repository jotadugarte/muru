import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';

/// Household User password hashing — distinct from AdminPasswordHasher. REQ-AUTH-002 / ADR-0002
class CaregiverPasswordHasher {
  static const int _iterations = 12000;
  static const int _saltBytes = 16;

  PasswordHash hash(String password, {String? salt}) {
    assert(password.length >= 8, 'pre: password length');
    final usedSalt = salt ?? _randomSalt();
    var digest = sha256.convert(utf8.encode('$usedSalt:$password'));
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    final encoded = '$usedSalt\$${digest.toString()}';
    assert(encoded.contains(r'$'), 'post: salted hash');
    assert(!encoded.contains(password), 'post: hash hides password');
    return PasswordHash(encoded);
  }

  bool verify(String password, PasswordHash stored) {
    assert(password.isNotEmpty, 'pre: password');
    final parts = stored.value.split(r'$');
    if (parts.length != 2) return false;
    final candidate = hash(password, salt: parts[0]);
    return candidate.value == stored.value;
  }

  String _randomSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
