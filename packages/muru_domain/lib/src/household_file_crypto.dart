import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'exceptions.dart';
import 'local_document.dart';
import 'value_objects.dart';

class ObjectKey {
  ObjectKey(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ObjectKey required');
  }
  final String value;

  static bool isSafeSegment(String value) {
    if (value.trim().isEmpty) return false;
    if (value.contains('/') || value.contains('\\') || value.contains('..')) {
      return false;
    }
    return true;
  }

  static ObjectKey forDocument({
    required HouseholdId householdId,
    required DocumentId documentId,
  }) {
    if (!isSafeSegment(householdId.value) || !isSafeSegment(documentId.value)) {
      throw ArgumentError('ObjectKey path segment');
    }
    return ObjectKey('${householdId.value}/${documentId.value}');
  }

  @override
  bool operator ==(Object other) => other is ObjectKey && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

class ContentHash {
  ContentHash(this.value) {
    if (value.trim().isEmpty) throw ArgumentError('ContentHash required');
  }
  final String value;
}

/// Automatic household secret. Never shown in UI. REQ-DOC-008
class HouseholdFileKey {
  HouseholdFileKey({
    required this.householdId,
    required List<int> secretBytes,
  }) : secretBytes = List<int>.unmodifiable(secretBytes) {
    if (secretBytes.length != 32) {
      throw ArgumentError('HouseholdFileKey must be 32 bytes');
    }
  }

  final HouseholdId householdId;
  final List<int> secretBytes;

  factory HouseholdFileKey.generate(HouseholdId householdId) {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return HouseholdFileKey(householdId: householdId, secretBytes: bytes);
  }
}

class HouseholdFileCipher {
  HouseholdFileCipher({AesGcm? algorithm})
      : _algorithm = algorithm ?? AesGcm.with256bits();

  final AesGcm _algorithm;

  Future<List<int>> encrypt({
    required HouseholdFileKey key,
    required List<int> plaintext,
  }) async {
    assert(plaintext.isNotEmpty, 'pre: plaintext');
    final box = await _algorithm.encrypt(
      plaintext,
      secretKey: SecretKey(key.secretBytes),
    );
    final sealed = box.concatenation();
    assert(sealed.isNotEmpty, 'post: ciphertext');
    return sealed;
  }

  Future<List<int>> decrypt({
    required HouseholdFileKey? key,
    required List<int> ciphertext,
  }) async {
    if (key == null) throw HouseholdFileDecryptException();
    try {
      final box = SecretBox.fromConcatenation(
        ciphertext,
        nonceLength: _algorithm.nonceLength,
        macLength: _algorithm.macAlgorithm.macLength,
      );
      final opened = await _algorithm.decrypt(
        box,
        secretKey: SecretKey(key.secretBytes),
      );
      return opened;
    } catch (_) {
      throw HouseholdFileDecryptException();
    }
  }
}

class HouseholdFileAccess {
  HouseholdFileAccess({HouseholdFileCipher? cipher})
      : _cipher = cipher ?? HouseholdFileCipher();
  final HouseholdFileCipher _cipher;

  Future<List<int>> decryptForMember({
    required HouseholdFileKey key,
    required List<int> ciphertext,
    required HouseholdId memberHouseholdId,
    required bool signedIn,
  }) async {
    if (!signedIn || memberHouseholdId != key.householdId) {
      throw HouseholdFileAccessDeniedException();
    }
    return _cipher.decrypt(key: key, ciphertext: ciphertext);
  }
}

abstract class ObjectStorePort {
  Future<void> put(ObjectKey key, List<int> ciphertext);
  Future<List<int>?> get(ObjectKey key);
  Future<void> delete(ObjectKey key);
  bool get hasPublicUrl;
  bool get hasUnencryptedSpare;
}

class MemoryObjectStore implements ObjectStorePort {
  final Map<String, List<int>> _objects = {};
  static const int _maxObjects = 100000;

  @override
  bool get hasPublicUrl => false;

  @override
  bool get hasUnencryptedSpare => false;

  @override
  Future<void> put(ObjectKey key, List<int> ciphertext) async {
    assert(_objects.length < _maxObjects, 'pre: store bounded');
    assert(ciphertext.isNotEmpty, 'pre: ciphertext');
    if (_objects.containsKey(key.value)) return;
    _objects[key.value] = List<int>.from(ciphertext);
    assert(_objects.containsKey(key.value), 'post: stored');
  }

  @override
  Future<List<int>?> get(ObjectKey key) async => _objects[key.value];

  @override
  Future<void> delete(ObjectKey key) async {
    assert(key.value.isNotEmpty, 'pre: key');
    _objects.remove(key.value);
    assert(!_objects.containsKey(key.value), 'post: deleted');
  }
}

/// Filesystem-style store is not wired here; vendor brand deferred. ADR-0003
class StoredObject {
  StoredObject({
    required this.key,
    required this.householdId,
    required this.documentId,
    required this.ciphertext,
    this.contentHash,
  });
  final ObjectKey key;
  final HouseholdId householdId;
  final DocumentId documentId;
  final Uint8List ciphertext;
  final ContentHash? contentHash;
}
