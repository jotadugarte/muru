import 'dart:io';

import 'package:muru_api/src/sync_http.dart';
import 'package:test/test.dart';

void main() {
  test(
    '[REQ-ARCH-001] production missing MURU_PG_HOST does not use localhost',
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
    '[REQ-ARCH-001] production blank MURU_PG_HOST does not use localhost',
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

  test('[REQ-ARCH-001] production uses the explicit MURU_PG_HOST', () {
    expect(
      postgresHostFromEnv(
        const {'MURU_PG_HOST': 'db.internal'},
        isProduction: true,
      ),
      'db.internal',
    );
  });

  test(
    '[REQ-ARCH-001] local or test may default missing host to localhost',
    () {
      expect(
        postgresHostFromEnv(const {}, isProduction: false),
        'localhost',
      );
    },
  );

  test('[REQ-ARCH-001] local or test still uses an explicit host', () {
    expect(
      postgresHostFromEnv(
        const {'MURU_PG_HOST': '127.0.0.1'},
        isProduction: false,
      ),
      '127.0.0.1',
    );
  });

  test('[REQ-ARCH-001] unset MURU_ENV is treated as production', () {
    expect(isProductionPgEnv(const {}), isTrue);
    expect(isProductionPgEnv(const {'MURU_ENV': 'production'}), isTrue);
    expect(isProductionPgEnv(const {'MURU_ENV': 'local'}), isFalse);
    expect(isProductionPgEnv(const {'MURU_ENV': 'test'}), isFalse);
  });

  test(
    '[REQ-ARCH-001] production connect from env fails when host is missing',
    () {
      expect(
        () => connectSyncStoreFromEnv(environment: const {}),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    '[REQ-ARCH-001] local connect from env still reaches muru_test',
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
    '[REQ-ARCH-001] API product sources do not silently default host',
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
