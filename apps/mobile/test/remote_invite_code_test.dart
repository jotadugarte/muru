import 'package:flutter_test/flutter_test.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_sync/muru_sync.dart';

void main() {
  test('[REQ-INV-001] mobile remote invite succeeds with the on-screen code',
      () async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    final invites = InviteService(
      repo: repo,
      email: FakeEmailDelivery(),
      sms: FakeSmsDelivery(),
    );
    final controller = CimientosFlowController(
      repo: repo,
      invites: invites,
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
      deepLinks: MagicLinkDeepLinkStub(),
      remoteIssueInvite: ({required String inviteeContact}) async {
        return (code: 'ZZ99AA', magicToken: '');
      },
    );

    await controller.createHousehold();
    await controller.showInviteCode();
    expect(controller.inviteCode, 'ZZ99AA');
    expect(controller.status, 'invite-ready');
  });
}
