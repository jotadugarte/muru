import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('[REQ-SYNC-001] pushLocalPetsToRemote pet loop has a hard release bound', () {
    final src = File('lib/src/sync_client.dart').readAsStringSync();
    final start = src.indexOf('Future<void> pushLocalPetsToRemote');
    expect(start, greaterThan(0));
    final end = src.indexOf('Future<void> pushPrimerProducto', start);
    final body = src.substring(start, end);
    expect(body, contains('if (p >= maxPets) break;'));
    expect(body, contains('_pushChunked'));
  });
}
