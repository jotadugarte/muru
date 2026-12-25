import 'dart:convert';
import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muru_api/src/household_auth.dart';
import 'package:muru_api/src/sync_http.dart';
import 'package:test/test.dart';

import '../routes/auth/invite/issue.dart' as invite_issue;
import '../routes/sync/pull.dart' as sync_pull;
import '../routes/sync/push.dart' as sync_push;

class _MockRequestContext extends Mock implements RequestContext {}

class _MockRequest extends Mock implements Request {}

void main() {
  late HouseholdAuthMemory auth;
  late HouseholdHttpHandlers http;
  late String token;

  setUp(() async {
    auth = HouseholdAuthMemory();
    http = HouseholdHttpHandlers(auth);
    final registered = await http.register(
      email: 'token-spaces@muru.app',
      password: 'secret123',
    );
    token = registered.body['token']! as String;
  });

  test('[REQ-AUTH-001] bearer gate keeps original session token spaces',
      () async {
    expect(
      await requireHouseholdBearer(
        auth: auth,
        authorizationHeader: 'Bearer  $token',
      ),
      isNull,
    );
    expect(
      await requireHouseholdBearer(
        auth: auth,
        authorizationHeader: 'Bearer $token ',
      ),
      isNull,
    );
    expect(
      await requireHouseholdBearer(
        auth: auth,
        authorizationHeader: 'Bearer    ',
      ),
      isNull,
    );
    expect(
      await requireHouseholdBearer(
        auth: auth,
        authorizationHeader: 'Bearer $token',
      ),
      isNotNull,
    );
  });

  test('[REQ-AUTH-001] handler session lookup keeps original token spaces',
      () async {
    final padded = await http.sessionFromBearer(
      authorization: 'Bearer  $token',
    );
    expect(padded.status, 401);
    final blank = await http.sessionFromBearer(authorization: 'Bearer    ');
    expect(blank.status, 401);
    final ok = await http.sessionFromBearer(authorization: 'Bearer $token');
    expect(ok.status, 200);
  });

  test('[REQ-AUTH-001] invite issue rejects a padded session token', () async {
    final context = _MockRequestContext();
    final request = _MockRequest();
    when(() => context.request).thenReturn(request);
    when(() => context.read<HouseholdAuthMemory>()).thenReturn(auth);
    when(() => request.method).thenReturn(HttpMethod.post);
    when(() => request.headers).thenReturn({
      'authorization': 'Bearer  $token',
    });
    when(() => request.json()).thenAnswer(
      (_) async => {'inviteeContact': 'friend@muru.app'},
    );
    final response = await invite_issue.onRequest(context);
    expect(response.statusCode, 401);
  });

  test('[REQ-AUTH-001] sync pull rejects a padded session token', () async {
    final context = _MockRequestContext();
    final request = _MockRequest();
    when(() => context.request).thenReturn(request);
    when(() => context.read<HouseholdAuthMemory>()).thenReturn(auth);
    when(() => request.method).thenReturn(HttpMethod.get);
    when(() => request.uri).thenReturn(Uri.parse('http://localhost/sync/pull'));
    when(() => request.headers).thenReturn({
      'authorization': 'Bearer $token ',
    });
    final response = await sync_pull.onRequest(context);
    expect(response.statusCode, 401);
  });

  test('[REQ-AUTH-001] sync push rejects a padded session token', () async {
    final context = _MockRequestContext();
    final request = _MockRequest();
    when(() => context.request).thenReturn(request);
    when(() => context.read<HouseholdAuthMemory>()).thenReturn(auth);
    when(() => request.method).thenReturn(HttpMethod.post);
    when(() => request.headers).thenReturn({
      'authorization': 'Bearer  $token',
    });
    when(() => request.json()).thenAnswer((_) async => {'rows': <Object>[]});
    final response = await sync_push.onRequest(context);
    expect(response.statusCode, 401);
  });

  test('[REQ-AUTH-001] persisted session reload keeps original token spaces',
      () async {
    final dir = await Directory.systemTemp.createTemp('muru-auth-token-');
    final path = '${dir.path}/auth.json';
    addTearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
    final persisted = HouseholdAuthMemory(persistPath: path);
    final handlers = HouseholdHttpHandlers(persisted);
    final registered = await handlers.register(
      email: 'persist-token@muru.app',
      password: 'secret123',
    );
    final original = registered.body['token']! as String;
    final raw = jsonDecode(await File(path).readAsString()) as Map;
    final sessions = raw['sessions'] as List<dynamic>;
    final first = Map<String, Object?>.from(sessions.first as Map);
    first['token'] = ' $original';
    sessions[0] = first;
    await File(path).writeAsString(jsonEncode(raw));

    final reloaded = HouseholdAuthMemory(persistPath: path);
    await reloaded.loadPersisted();
    expect(await reloaded.sessionForToken(' $original'), isNotNull);
    expect(await reloaded.sessionForToken(original), isNull);
  });
}
