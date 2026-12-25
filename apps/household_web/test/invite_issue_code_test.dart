import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_household_web/api_auth_client.dart';

void main() {
  test('[REQ-INV-001] household web invite succeeds with the on-screen code',
      () async {
    final client = ApiAuthClient(
      baseUrl: 'http://example.test',
      client: MockClient((request) async {
        return http.Response(jsonEncode({'code': 'WEB123'}), 200);
      }),
    );
    final issued = await client.issueInvite(
      token: 'hh-owner',
      inviteeContact: 'friend@muru.app',
    );
    expect(issued, isNotNull);
    expect(issued!.code, 'WEB123');
  });
}
