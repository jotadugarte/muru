import 'dart:io';

import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../routes/_middleware.dart' as middleware;

class _MockStdout extends Mock implements Stdout {}

void main() {
  test(
    '[REQ-AUTH-003] practice mail file keeps the reset link out of the log',
    () async {
      final dir = await Directory.systemTemp.createTemp('muru-practice-mail-');
      final path = '${dir.path}/practice.txt';
      addTearDown(() async {
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      });

      const email = 'practice-reset@muru.app';
      const link = 'https://household.muru.app/reset?token=practice-secret';
      final lines = <String>[];
      final captured = _MockStdout();
      when(() => captured.writeln(any())).thenAnswer((invocation) {
        lines.add('${invocation.positionalArguments.first}');
      });

      await IOOverrides.runZoned(
        () => middleware.deliverHouseholdSend(
          channel: 'MAIL',
          to: email,
          link: link,
          environment: {
            'MURU_ENV': 'test',
            'MURU_HOUSEHOLD_PRACTICE_MAIL_FILE': path,
          },
        ),
        stderr: () => captured,
      );

      final written = await File(path).readAsString();
      expect(written, contains(link));
      expect(written, contains(email));
      final joined = lines.join('\n');
      expect(joined, contains('attempt'));
      expect(joined, contains('success'));
      expect(joined, isNot(contains(link)));
      expect(joined, isNot(contains(email)));
    },
  );
}
