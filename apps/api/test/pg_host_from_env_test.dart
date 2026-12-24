import 'dart:io';

import 'package:muru_api/src/sync_http.dart';
import 'package:test/test.dart';

void main() {
  test(
    '[REQ-ARCH-002] production missing MURU_PG_HOST does not use localhost',
    () {
      expect(
        () => postgresHostFromEnv(const {}, isProduction: true),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_HOST'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production blank MURU_PG_HOST does not use localhost',
    () {
      expect(
        () => postgresHostFromEnv(
          const {'MURU_PG_HOST': '   '},
          isProduction: true,
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('[REQ-ARCH-002] production uses the explicit MURU_PG_HOST', () {
    expect(
      postgresHostFromEnv(
        const {'MURU_PG_HOST': 'db.internal'},
        isProduction: true,
      ),
      'db.internal',
    );
  });

  test(
    '[REQ-ARCH-002] local or test may default missing host to localhost',
    () {
      expect(
        postgresHostFromEnv(const {}, isProduction: false),
        'localhost',
      );
    },
  );

  test('[REQ-ARCH-002] local or test still uses an explicit host', () {
    expect(
      postgresHostFromEnv(
        const {'MURU_PG_HOST': '127.0.0.1'},
        isProduction: false,
      ),
      '127.0.0.1',
    );
  });

  test('[REQ-ARCH-002] unset MURU_ENV is treated as production', () {
    expect(isProductionPgEnv(const {}), isTrue);
    expect(isProductionPgEnv(const {'MURU_ENV': 'production'}), isTrue);
    expect(isProductionPgEnv(const {'MURU_ENV': 'local'}), isFalse);
    expect(isProductionPgEnv(const {'MURU_ENV': 'test'}), isFalse);
  });

  test(
    '[REQ-ARCH-002] production connect from env fails when host is missing',
    () {
      expect(
        () => connectSyncStoreFromEnv(environment: const {}),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    '[REQ-ARCH-002] local connect from env still reaches muru_test',
    () async {
      final store = await connectSyncStoreFromEnv(
        environment: const {
          'MURU_ENV': 'test',
          'MURU_PG_HOST': 'localhost',
          'MURU_PG_PORT': '5432',
          'MURU_PG_DB': 'muru_test',
          'MURU_PG_USER': 'muru',
          'MURU_PG_PASSWORD': 'muru',
          'MURU_PG_SSL': 'disable',
        },
      );
      addTearDown(store.close);
      expect(store.health(), 'ok');
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses missing MURU_PG_DB',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_USER': 'prod_user',
            'MURU_PG_PASSWORD': 'prod_pass',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_DB'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses blank MURU_PG_DB',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_DB': '   ',
            'MURU_PG_USER': 'prod_user',
            'MURU_PG_PASSWORD': 'prod_pass',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_DB'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses missing MURU_PG_USER',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_DB': 'prod_db',
            'MURU_PG_PASSWORD': 'prod_pass',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_USER'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses blank MURU_PG_USER',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_DB': 'prod_db',
            'MURU_PG_USER': '   ',
            'MURU_PG_PASSWORD': 'prod_pass',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_USER'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses missing MURU_PG_PASSWORD',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_DB': 'prod_db',
            'MURU_PG_USER': 'prod_user',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_PASSWORD'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production connect refuses blank MURU_PG_PASSWORD',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_HOST': 'db.internal',
            'MURU_PG_DB': 'prod_db',
            'MURU_PG_USER': 'prod_user',
            'MURU_PG_PASSWORD': '   ',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_PASSWORD'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production keeps password spaces and still refuses blank',
    () {
      expect(
        postgresPasswordFromEnv(
          const {'MURU_PG_PASSWORD': ' prod pass '},
          isProduction: true,
        ),
        ' prod pass ',
      );
      expect(
        () => postgresPasswordFromEnv(
          const {'MURU_PG_PASSWORD': '   '},
          isProduction: true,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_PASSWORD'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] production startup refuses missing Postgres settings',
    () {
      expect(
        () => requireProductionPostgresSettings(const {
          'MURU_PG_HOST': 'db.internal',
          'MURU_PG_DB': 'prod_db',
          'MURU_PG_USER': 'prod_user',
        }),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_PASSWORD'),
          ),
        ),
      );
      expect(
        () => requireProductionPostgresSettings(const {
          'MURU_ENV': 'local',
        }),
        returnsNormally,
      );
    },
  );

  test(
    '[REQ-ARCH-002] API entry refuses production listen before serving',
    () {
      final src = File('main.dart').readAsStringSync();
      final gateAt = src.indexOf('requireProductionPostgresSettings()');
      final serveAt = src.indexOf('return serve(handler, ip, port)');
      expect(gateAt, greaterThanOrEqualTo(0));
      expect(serveAt, greaterThanOrEqualTo(0));
      expect(gateAt, lessThan(serveAt));
    },
  );

  test(
    '[REQ-ARCH-002] production connect still refuses missing MURU_PG_HOST',
    () {
      expect(
        () => connectSyncStoreFromEnv(
          environment: const {
            'MURU_ENV': 'production',
            'MURU_PG_DB': 'prod_db',
            'MURU_PG_USER': 'prod_user',
            'MURU_PG_PASSWORD': 'prod_pass',
          },
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('MURU_PG_HOST'),
          ),
        ),
      );
    },
  );

  test(
    '[REQ-ARCH-002] local or test practice defaults stay named muru',
    () {
      final src = File('lib/src/sync_http.dart').readAsStringSync();
      expect(src.contains("key: 'MURU_PG_DB'"), isTrue);
      expect(src.contains("key: 'MURU_PG_USER'"), isTrue);
      expect(src.contains("key: 'MURU_PG_PASSWORD'"), isTrue);
      expect(
        RegExp(r"practiceDefault: 'muru'").allMatches(src).length,
        5,
      );
    },
  );

  test(
    '[REQ-ARCH-002] local or test may keep practice database user and password',
    () async {
      final store = await connectSyncStoreFromEnv(
        environment: const {
          'MURU_ENV': 'test',
          'MURU_PG_HOST': 'localhost',
          'MURU_PG_DB': 'muru_test',
          'MURU_PG_SSL': 'disable',
        },
      );
      addTearDown(store.close);
      expect(store.health(), 'ok');
    },
  );

  test(
    '[REQ-ARCH-002] port may default to 5432',
    () async {
      final store = await connectSyncStoreFromEnv(
        environment: const {
          'MURU_ENV': 'test',
          'MURU_PG_HOST': 'localhost',
          'MURU_PG_DB': 'muru_test',
          'MURU_PG_USER': 'muru',
          'MURU_PG_PASSWORD': 'muru',
          'MURU_PG_SSL': 'disable',
        },
      );
      addTearDown(store.close);
      expect(store.health(), 'ok');
    },
  );

  test(
    '[REQ-ARCH-002] API product sources do not silently default host',
    () {
      final roots = <Directory>[
        Directory('lib'),
        Directory('routes'),
      ];
      final hits = <String>[];
      var n = 0;
      const maxFiles = 500;
      for (final root in roots) {
        if (n >= maxFiles) break;
        for (final entity in root.listSync(recursive: true)) {
          n += 1;
          if (n >= maxFiles) break;
          if (entity is! File || !entity.path.endsWith('.dart')) continue;
          final src = entity.readAsStringSync();
          if (src.contains("?? 'localhost'") ||
              src.contains('?? "localhost"')) {
            hits.add(entity.path);
          }
        }
      }
      expect(hits, isEmpty, reason: hits.join(', '));
    },
  );
}
