import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('[REQ-AUTH-001] mobile invite send keeps original authToken spaces', () {
    final src = File('lib/cimientos_flow.dart').readAsStringSync();
    expect(src, isNot(contains('authToken?.trim()')));
    expect(src, contains('authToken'));
  });
}
