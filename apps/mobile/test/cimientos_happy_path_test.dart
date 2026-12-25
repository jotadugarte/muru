import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_sync/muru_sync.dart';

/// End-to-end Cimientos happy path with fakes. REQ-HOG-001 / REQ-INV-001 / REQ-SYNC-001
void main() {
  testWidgets('[REQ-HOG-001] create household, invite, accept, sync', (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    final email = FakeEmailDelivery();
    final sms = FakeSmsDelivery();
    final invites = InviteService(repo: repo, email: email, sms: sms);
    final api = FakeSyncApi();
    final sync = SyncClient(repo: repo, api: api);
    final deepLinks = MagicLinkDeepLinkStub();
    final controller = CimientosFlowController(
      repo: repo,
      invites: invites,
      sync: sync,
      deepLinks: deepLinks,
    );

    await tester.pumpWidget(
      MaterialApp(home: CimientosHome(controller: controller)),
    );

    await tester.tap(find.text('Create household'));
    await tester.pumpAndSettle();
    expect(find.text('Status: household-ready'), findsOneWidget);

    await tester.tap(find.text('Show invite code'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Code:'), findsOneWidget);
    expect(email.sent, isNotEmpty);
    expect(sms.sent, isNotEmpty);
    expect(deepLinks.lastToken, isNotEmpty);

    await tester.tap(find.text('Accept invite'));
    await tester.pumpAndSettle();
    expect(find.text('Status: accepted'), findsOneWidget);
    expect(await repo.householdForUser(UserId('u-join')), isNotNull);

    await tester.tap(find.text('Sync'));
    await tester.pumpAndSettle();
    expect(find.text('Status: synced'), findsOneWidget);
    expect(api.pushed, isNotEmpty);
  });
}
