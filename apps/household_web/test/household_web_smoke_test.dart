import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/browser_document_store.dart';
import 'package:muru_household_web/household_shell.dart';
import 'package:muru_household_web/main.dart';

/// REQ-WEB-001 / REQ-AUTH-002 / D3-5=A / D3-6′=A′ / D3-4=A
void main() {
  testWidgets('app loads auth gate then shell modules [REQ-WEB-001]', (tester) async {
    final boot = HouseholdWebBootstrap();
    addTearDown(boot.db.close);

    await tester.pumpWidget(HouseholdWebApp(boot: boot));
    expect(find.text('Müru — entrar'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth-email')), 'maria@muru.app');
    await tester.enterText(find.byKey(const Key('auth-password')), 'secret123');
    await tester.tap(find.byKey(const Key('auth-register')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shell-title')), findsOneWidget);
    for (final id in HouseholdShell.moduleIds) {
      expect(find.byKey(Key('nav-$id')), findsOneWidget);
    }
  });

  test('web calendar bridge never hits Google/Apple ports [REQ-WEB-001]', () async {
    final boot = HouseholdWebBootstrap();
    addTearDown(boot.db.close);
    final event = CalendarEvent(
      id: CalendarEventId('e1'),
      householdId: HouseholdId('h1'),
      petId: null,
      title: 'Vet',
      kind: EventKind.vet,
      status: CalendarEventStatus.pending,
      startsAt: DateTime.utc(2026, 1, 1),
    );
    final out = await boot.calendarPush.pushCreateOrUpdate(event);
    expect(out.title, 'Vet');
    expect(boot.calendarPush.portsWereInvoked, isFalse);
    expect(boot.calendarPush.blockedPushCount, 1);
  });

  test('browser docs guidance is household store [REQ-WEB-001]', () {
    expect(
      BrowserLocalDocumentStore.guidance.toLowerCase(),
      contains('every device'),
    );
    expect(
      BrowserLocalDocumentStore.guidance.toLowerCase(),
      contains('encrypted'),
    );
    expect(
      BrowserLocalDocumentStore.guidance.toLowerCase(),
      contains('does not keep a copy'),
    );
  });

  test('launch URI maps invite and reset tokens [REQ-AUTH-003][REQ-WEB-001]', () {
    final invite = parseHouseholdWebLaunchUri(
      Uri.parse('https://household.muru.app/invite?token=ml-ABCDEF'),
    );
    expect(invite.inviteToken, 'ml-ABCDEF');
    expect(invite.resetToken, isNull);

    final reset = parseHouseholdWebLaunchUri(
      Uri.parse('https://household.muru.app/reset?token=rst'),
    );
    expect(reset.resetToken, 'rst');
    expect(reset.inviteToken, isNull);
  });

  testWidgets('register binds session household into shell [REQ-AUTH-001]', (tester) async {
    final boot = HouseholdWebBootstrap();
    addTearDown(boot.db.close);

    await tester.pumpWidget(HouseholdWebApp(boot: boot));
    await tester.enterText(find.byKey(const Key('auth-email')), 'maria@muru.app');
    await tester.enterText(find.byKey(const Key('auth-password')), 'secret123');
    await tester.tap(find.byKey(const Key('auth-register')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shell-title')), findsOneWidget);
  });
}
