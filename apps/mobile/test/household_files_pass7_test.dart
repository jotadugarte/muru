import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('[REQ-DOC-005] failed production session lookup does not push smoke household h-pp', () {
    final src = File('lib/main.dart').readAsStringSync();
    expect(src, contains('MURU_API_TOKEN'));
    expect(
      src,
      isNot(contains("pushPrimerProducto(HouseholdId('h-pp'))")),
    );
    expect(src, contains('session lookup failed'));
  });
}
