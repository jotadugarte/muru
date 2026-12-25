import 'package:muru_api/src/household_auth.dart';
import 'package:test/test.dart';

void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;

  setUp(() {
    auth = HouseholdAuthMemory();
    http = HouseholdHttpHandlers(auth);
  });

  test('[REQ-INV-001] invite issue returns the on-screen code without secrets',
      () async {
    final owner = await http.register(
      email: 'invite-body@muru.app',
      password: 'secret123',
    );
    final issued = await http.issueInvite(
      authorization: 'Bearer ${owner.body['token']}',
      inviteeContact: 'friend@muru.app',
      inviteePhone: '+5067000',
    );
    expect(issued.status, 200);
    expect(issued.body['code'], isNotEmpty);
    expect(issued.body.containsKey('magicToken'), isFalse);
    expect(issued.body.containsKey('webLink'), isFalse);
    expect(auth.inviteLinksSent, isNotEmpty);
    expect(auth.inviteLinksSent.last, contains('/invite?token='));
  });
}
