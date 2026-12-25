import 'dart:io';

import 'package:mocktail/mocktail.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:test/test.dart';

import '../routes/_middleware.dart' as middleware;

class _MockStdout extends Mock implements Stdout {}

void main() {
  late HouseholdAuthMemory store;
  late HouseholdHttpHandlers http;

  setUp(() async {
    store = await middleware.ensureHouseholdAuthStore();
    http = HouseholdHttpHandlers(store);
  });

  Future<List<String>> captureLogs(Future<void> Function() send) async {
    final lines = <String>[];
    final captured = _MockStdout();
    when(() => captured.writeln(any())).thenAnswer((invocation) {
      lines.add('${invocation.positionalArguments.first}');
    });
    when(captured.writeln).thenAnswer((_) {});
    await IOOverrides.runZoned(
      send,
      stderr: () => captured,
    );
    return lines;
  }

  void expectSecretFreeLog({
    required List<String> lines,
    required String email,
    required String link,
    String? phone,
  }) {
    final joined = lines.join('\n');
    expect(joined, isNotEmpty);
    expect(joined.toLowerCase(), contains('attempt'));
    expect(
      joined.toLowerCase().contains('success') ||
          joined.toLowerCase().contains('fail'),
      isTrue,
    );
    expect(joined, isNot(contains(email)));
    expect(joined, isNot(contains(link)));
    if (phone != null) {
      expect(joined, isNot(contains(phone)));
    }
  }

  test(
    '[REQ-AUTH-003] reset send logs attempt and outcome without secrets',
    () async {
      const email = 'reset-log@muru.app';
      final registered = await http.register(
        email: email,
        password: 'secret123',
      );
      expect(registered.status, 200);

      final lines = await captureLogs(() async {
        final result = await http.requestReset(email: email);
        expect(result.status, 200);
      });

      expect(store.resetLinksSent, isNotEmpty);
      expectSecretFreeLog(
        lines: lines,
        email: email,
        link: store.resetLinksSent.last,
      );
    },
  );

  test(
    '[REQ-INV-001] invite send logs attempt and outcome without secrets',
    () async {
      const email = 'invite-log-owner@muru.app';
      const invitee = 'invite-log-friend@muru.app';
      const phone = '+50670001111';
      final owner = await http.register(email: email, password: 'secret123');
      expect(owner.status, 200);

      final lines = await captureLogs(() async {
        final issued = await http.issueInvite(
          authorization: 'Bearer ${owner.body['token']}',
          inviteeContact: invitee,
          inviteePhone: phone,
        );
        expect(issued.status, 200);
      });

      expect(store.inviteLinksSent, isNotEmpty);
      expectSecretFreeLog(
        lines: lines,
        email: invitee,
        link: store.inviteLinksSent.last,
        phone: phone,
      );
      expect(lines.join('\n'), isNot(contains(email)));
    },
  );
}
