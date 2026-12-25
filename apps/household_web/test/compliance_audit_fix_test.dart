import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _fn(String src, String signature, String next) {
  final start = src.indexOf(signature);
  expect(start, greaterThanOrEqualTo(0), reason: signature);
  final end = src.indexOf(next, start + signature.length);
  expect(end, greaterThan(start), reason: next);
  return src.substring(start, end);
}

void main() {
  test('[REQ-WEB-001] web listed loops and rememberListed cap hold in release', () {
    final src = File('lib/household_web_files.dart').readAsStringSync();
    final remember = _fn(src, 'void rememberListed(', 'void _rememberInStore');
    expect(remember, contains('_listed.length >= _maxListed'));
    expect(
      _fn(src, 'List<DocumentId> get listedIds', 'Future<void> refreshListed'),
      contains('if (n >= max) break;'),
    );
    expect(
      _fn(src, 'void _dropUnlistedFromStore', 'void _forget'),
      contains('if (listedN >= _maxListed) break;'),
    );
  });

  test('[REQ-WEB-001] web add and replace have pre/post asserts', () {
    final src = File('lib/household_web_files.dart').readAsStringSync();
    for (final part in [
      _fn(src, 'Future<void> add({', 'Future<void> replace({'),
      _fn(src, 'Future<void> replace({', 'Future<void> delete(DocumentId id)'),
    ]) {
      expect(part, contains("'pre:"));
      expect(part, contains("'post:"));
    }
  });

  test('[REQ-WEB-001] web rememberListed sizeBytes is StorageBytes', () {
    final src = File('lib/household_web_files.dart').readAsStringSync();
    expect(src, contains('StorageBytes? sizeBytes'));
    expect(src.contains('int sizeBytes = 1'), isFalse);
  });
}
