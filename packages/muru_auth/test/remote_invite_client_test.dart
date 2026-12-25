import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:test/test.dart';

void main() {
  test('[REQ-INV-001] remote invite client succeeds with the on-screen code',
      () async {
    final client = RemoteInviteClient(
      baseUrl: 'http://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/auth/invite/issue');
        return http.Response(jsonEncode({'code': 'AB12CD'}), 200);
      }),
    );
    final issued = await client.issueInvite(
      token: 'hh-owner',
      inviteeContact: 'friend@muru.app',
    );
    expect(issued, isNotNull);
    expect(issued!.code, 'AB12CD');
  });
}
