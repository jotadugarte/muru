import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/sync_store.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../routes/admin/login.dart' as admin_login;
import '../routes/admin/plan/tiers/[id].dart' as admin_tier;
import '../routes/auth/invite/accept.dart' as invite_accept;
import '../routes/auth/invite/issue.dart' as invite_issue;
import '../routes/auth/login.dart' as login;
import '../routes/auth/register.dart' as register;
import '../routes/auth/reset.dart' as reset;
import '../routes/sync/push.dart' as sync_push;

class _MockRequestContext extends Mock implements RequestContext {}

class _MockRequest extends Mock implements Request {}

void main() {
  late HouseholdAuthMemory auth;
  late _MockRequestContext context;
  late _MockRequest request;

  setUp(() {
    auth = HouseholdAuthMemory();
    context = _MockRequestContext();
    request = _MockRequest();
    when(() => context.request).thenReturn(request);
    when(() => context.read<HouseholdAuthMemory>()).thenReturn(auth);
    when(() => request.method).thenReturn(HttpMethod.post);
    when(() => request.headers).thenReturn(const {});
  });

  Future<void> expectBadJson(
    Future<Response> Function() send,
  ) async {
    late final Response response;
    try {
      response = await send();
    } catch (error) {
      fail('expected HTTP 400, threw $error');
    }
    expect(response.statusCode, 400);
    expect(response.statusCode, isNot(500));
  }

  void stubJson(Object? value) {
    when(() => request.json()).thenAnswer((_) async => value);
  }

  void stubJsonThrow() {
    when(() => request.json()).thenThrow(const FormatException('bad json'));
  }

  group('household login JSON [REQ-AUTH-002]', () {
    test('[REQ-AUTH-002] login rejects a body that is not JSON', () async {
      stubJsonThrow();
      await expectBadJson(() => login.onRequest(context));
    });

    test(
      '[REQ-AUTH-002] login rejects a JSON value that is not an object',
      () async {
        stubJson('not-an-object');
        await expectBadJson(() => login.onRequest(context));
      },
    );

    test('[REQ-AUTH-002] login rejects email of the wrong type', () async {
      stubJson({'email': 12, 'password': 'secret123'});
      await expectBadJson(() => login.onRequest(context));
    });
  });

  group('household register JSON [REQ-AUTH-002]', () {
    test('[REQ-AUTH-002] register rejects a body that is not JSON', () async {
      stubJsonThrow();
      await expectBadJson(() => register.onRequest(context));
    });

    test(
      '[REQ-AUTH-002] register rejects a JSON value that is not an object',
      () async {
        stubJson(<String>['x']);
        await expectBadJson(() => register.onRequest(context));
      },
    );

    test(
      '[REQ-AUTH-002] register rejects password of the wrong type',
      () async {
        stubJson({'email': 'maria@muru.app', 'password': 99});
        await expectBadJson(() => register.onRequest(context));
      },
    );
  });

  group('household reset JSON [REQ-AUTH-003]', () {
    test('[REQ-AUTH-003] reset rejects a body that is not JSON', () async {
      stubJsonThrow();
      await expectBadJson(() => reset.onRequest(context));
    });

    test(
      '[REQ-AUTH-003] reset rejects a JSON value that is not an object',
      () async {
        stubJson(3);
        await expectBadJson(() => reset.onRequest(context));
      },
    );

    test('[REQ-AUTH-003] reset rejects email of the wrong type', () async {
      stubJson({'email': true});
      await expectBadJson(() => reset.onRequest(context));
    });
  });

  group('invite issue JSON [REQ-INV-001]', () {
    test(
      '[REQ-INV-001] invite issue rejects a body that is not JSON',
      () async {
        stubJsonThrow();
        await expectBadJson(() => invite_issue.onRequest(context));
      },
    );

    test(
      '[REQ-INV-001] invite issue rejects a JSON value that is not an object',
      () async {
        stubJson('invite');
        await expectBadJson(() => invite_issue.onRequest(context));
      },
    );

    test(
      '[REQ-INV-001] invite issue rejects inviteeContact of the wrong type',
      () async {
        stubJson({'inviteeContact': 1});
        await expectBadJson(() => invite_issue.onRequest(context));
      },
    );
  });

  group('invite accept JSON [REQ-INV-001]', () {
    test(
      '[REQ-INV-001] invite accept rejects a body that is not JSON',
      () async {
        stubJsonThrow();
        await expectBadJson(() => invite_accept.onRequest(context));
      },
    );

    test(
      '[REQ-INV-001] invite accept rejects a JSON value that is not an object',
      () async {
        stubJson(<Object>[]);
        await expectBadJson(() => invite_accept.onRequest(context));
      },
    );

    test(
      '[REQ-INV-001] invite accept rejects code of the wrong type',
      () async {
        stubJson({
          'code': 7,
          'email': 'friend@muru.app',
          'password': 'invitee99',
        });
        await expectBadJson(() => invite_accept.onRequest(context));
      },
    );
  });

  group('admin login JSON [REQ-ADMIN-001]', () {
    test(
      '[REQ-ADMIN-001] admin login rejects a body that is not JSON',
      () async {
        stubJsonThrow();
        await expectBadJson(() => admin_login.onRequest(context));
      },
    );

    test(
      '[REQ-ADMIN-001] admin login rejects a JSON value that is not an object',
      () async {
        stubJson('admin');
        await expectBadJson(() => admin_login.onRequest(context));
      },
    );

    test(
      '[REQ-ADMIN-001] admin login rejects email of the wrong type',
      () async {
        stubJson({'email': 1, 'password': 'secret123'});
        await expectBadJson(() => admin_login.onRequest(context));
      },
    );
  });

  group('admin plan tier JSON [REQ-PLAN-002]', () {
    test(
      '[REQ-PLAN-002] tier update rejects a body that is not JSON',
      () async {
        when(() => request.method).thenReturn(HttpMethod.put);
        stubJsonThrow();
        await expectBadJson(() => admin_tier.onRequest(context, 'free'));
      },
    );

    test(
      '[REQ-PLAN-002] tier update rejects a JSON value that is not an object',
      () async {
        when(() => request.method).thenReturn(HttpMethod.put);
        stubJson('tier');
        await expectBadJson(() => admin_tier.onRequest(context, 'free'));
      },
    );

    test(
      '[REQ-PLAN-002] tier update rejects a nested field of the wrong type',
      () async {
        final store = await SyncStore.connect(
          endpoint: 'localhost',
          port: 5432,
          database: 'muru_test',
          username: 'muru',
          password: 'muru',
          sslMode: SslMode.disable,
        );
        await store.resetForTests();
        await store.adminAuth.createAdmin(
          id: AdminUserId('adm-json'),
          email: EmailAddress('json-admin@muru.test'),
          password: 'write-secret',
        );
        final session = await store.adminAuth.login(
          email: EmailAddress('json-admin@muru.test'),
          password: 'write-secret',
        );
        await store.close();
        when(() => request.method).thenReturn(HttpMethod.put);
        when(() => request.headers).thenReturn({
          'authorization': 'Bearer ${session!.token}',
        });
        stubJson({
          'maxSeats': 'two',
          'maxLocalDocumentBytes': 1024,
          'maxPets': 1,
          'features': {'ai': false, 'plusPermissions': false},
        });
        await expectBadJson(() => admin_tier.onRequest(context, 'free'));
      },
    );
  });

  group('sync push JSON [REQ-SYNC-001]', () {
    late String token;

    setUp(() async {
      final registered = await HouseholdHttpHandlers(auth).register(
        email: 'push@muru.app',
        password: 'secret123',
      );
      token = registered.body['token']! as String;
      when(() => request.headers).thenReturn({
        'authorization': 'Bearer $token',
      });
    });

    test('[REQ-SYNC-001] sync push rejects a body that is not JSON', () async {
      stubJsonThrow();
      await expectBadJson(() => sync_push.onRequest(context));
    });

    test(
      '[REQ-SYNC-001] sync push rejects a JSON value that is not an object',
      () async {
        stubJson('rows');
        await expectBadJson(() => sync_push.onRequest(context));
      },
    );

    test('[REQ-SYNC-001] sync push rejects a row that is not a map', () async {
      stubJson({
        'rows': ['not-a-map'],
      });
      await expectBadJson(() => sync_push.onRequest(context));
    });
  });
}
