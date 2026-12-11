import 'package:flutter/material.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_sync/muru_sync.dart';

void main() {
  final db = MuruDatabase.memory();
  final repo = CimientosRepository(db);
  final controller = CimientosFlowController(
    repo: repo,
    invites: InviteService(
      repo: repo,
      email: FakeEmailDelivery(),
      sms: FakeSmsDelivery(),
    ),
    sync: SyncClient(repo: repo, api: FakeSyncApi()),
    deepLinks: MagicLinkDeepLinkStub(),
  );
  runApp(MaterialApp(home: CimientosHome(controller: controller)));
}
