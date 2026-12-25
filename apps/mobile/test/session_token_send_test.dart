import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muru_auth/muru_auth.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/cimientos_flow.dart';
import 'package:muru_sync/muru_sync.dart';

void main() {
  test('[REQ-AUTH-001] mobile invite send keeps original authToken spaces',
      () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final authorization = server.first.then((socket) async {
      final chunks = <int>[];
      await for (final data in socket) {
        chunks.addAll(data);
        final text = utf8.decode(chunks, allowMalformed: true);
        final end = text.indexOf('\r\n\r\n');
        if (end < 0) continue;
        final header = text
            .substring(0, end)
            .split('\r\n')
            .firstWhere((line) => line.toLowerCase().startsWith('authorization:'));
        const body = '{"code":"AB12CD"}';
        socket.write(
          'HTTP/1.1 200 OK\r\n'
          'content-type: application/json\r\n'
          'content-length: ${body.length}\r\n'
          '\r\n'
          '$body',
        );
        await socket.flush();
        await socket.close();
        return header.substring('authorization:'.length);
      }
      return null;
    });

    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final repo = CimientosRepository(db);
    const token = ' hh-owner-token ';
    final controller = CimientosFlowController(
      repo: repo,
      invites: InviteService(
        repo: repo,
        email: FakeEmailDelivery(),
        sms: FakeSmsDelivery(),
      ),
      sync: SyncClient(repo: repo, api: FakeSyncApi()),
      deepLinks: MagicLinkDeepLinkStub(),
      apiBase: 'http://127.0.0.1:${server.port}',
      authToken: token,
    );

    await controller.createHousehold();
    await controller.showInviteCode();

    expect(await authorization, ' Bearer $token');
    expect(controller.inviteCode, 'AB12CD');
  });
}
