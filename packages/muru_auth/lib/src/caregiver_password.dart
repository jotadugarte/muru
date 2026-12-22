import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:muru_domain/muru_domain.dart';

/// Household User password hashing — distinct from AdminPasswordHasher. REQ-AUTH-002 / ADR-0002
class CaregiverPasswordHasher {
  static const int _iterations = 12000;
  static const int _saltBytes = 16;
  static const int minPasswordLength = 8;

  PasswordHash hash(String password, {String? salt}) {
    if (password.length < minPasswordLength) {
      throw ArgumentError(
        'password must be at least $minPasswordLength characters',
      );
    }
    final usedSalt = salt ?? _randomSalt();
    var digest = sha256.convert(utf8.encode('$usedSalt:$password'));
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    final encoded = '$usedSalt\$${digest.toString()}';
    if (!encoded.contains(r'$') || encoded.contains(password)) {
      throw StateError('hash must be salted and hide the password');
    }
    return PasswordHash(encoded);
  }

  bool verify(String password, PasswordHash stored) {
    if (password.length < minPasswordLength) return false;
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
