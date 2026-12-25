import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('[REQ-WEB-001] web session pet push failure is not swallowed before a file write', () {
    final src = File('lib/app_bootstrap.dart').readAsStringSync();
    final start = src.indexOf('Future<void> pushSessionPets()');
    final end = src.indexOf('static Future<HouseholdId> _resolveHouseholdId');
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final body = src.substring(start, end);
    expect(body, contains('pushLocalPetsToRemote'));
    expect(body.contains('} catch (_) {}'), isFalse);
  });
}
