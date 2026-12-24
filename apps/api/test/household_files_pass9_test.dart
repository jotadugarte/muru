import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('household file handlers take DocumentId and PetId', () {
    final src = File('lib/src/household_files.dart').readAsStringSync();
    expect(src, contains('required DocumentId documentId'));
    expect(src, contains('required PetId petId'));
  });
}
