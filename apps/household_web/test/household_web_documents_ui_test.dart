import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_household_web/app_bootstrap.dart';
import 'package:muru_household_web/household_web_documents_home.dart';
import 'package:muru_household_web/household_web_files.dart';
import 'package:muru_household_web/household_web_zip.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/incidents_flow.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/primer_producto_flow.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

/// REQ-WEB-001 / REQ-DOC-005 — household web screens use the household store
void main() {
  test('[REQ-PLAN-002] web bootstrap store and upload caps come from the plan catalog', () async {
    final boot = HouseholdWebBootstrap();
    addTearDown(boot.db.close);
    await boot.repo.cachePlanCatalog([
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxFileSizeBytes: 40,
        uploadPaceFiles: 5,
        uploadPaceWindowMinutes: 10,
      ),
    ]);
    await boot.applyCatalogLimits();
    await boot.primer.addLocalDoc(sizeBytes: 41);
    expect(boot.primer.status, isNot('doc-saved'));
  });

  testWidgets(
    '[REQ-DOC-005] web Primer add uploads and open downloads without a browser copy',
    (tester) async {
      final api = FakeHouseholdFileApi();
      final boot = HouseholdWebBootstrap(fileApi: api);
      addTearDown(boot.db.close);
      expect(boot.webFiles, isA<HouseholdWebFileClient>());

      await tester.pumpWidget(
        MaterialApp(home: PrimerProductoHome(controller: boot.primer)),
      );
      await tester.tap(find.text('Add local PDF'));
      await tester.pumpAndSettle();
      expect(api.remote, isNotEmpty);
      expect(
        boot.webFiles.hasDurableCopy(DocumentId(api.remote.keys.first)),
        isFalse,
      );

      await tester.tap(find.text('Open household file'));
      await tester.pumpAndSettle();
      expect(boot.primer.openedBytes, isNotEmpty);
      expect(
        boot.webFiles.hasDurableCopy(DocumentId(api.remote.keys.first)),
        isFalse,
      );
    },
  );

  test('[REQ-WEB-001] web add without internet does not keep a browser copy', () async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    boot.webFiles.online = false;
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isEmpty);
    expect(boot.primer.status, isNot('doc-saved'));
    expect(boot.webFiles.error, isNotNull);
  });

  testWidgets('[REQ-DOC-002] web Salud health vault doc uploads to the household store', (
    tester,
  ) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: boot.salud)),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add health vault doc'));
    await tester.tap(find.text('Add health vault doc'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
  });

  testWidgets('[REQ-INC-001] web incident photo attach uploads to the household store', (
    tester,
  ) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: IncidentsHome(controller: boot.incidents),
      ),
    );
    await tester.ensureVisible(find.text('Open active pet'));
    await tester.tap(find.text('Open active pet'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('More information'));
    await tester.tap(find.text('More information'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Attach photo metadata'));
    await tester.tap(find.text('Attach photo metadata'));
    await tester.pumpAndSettle();
    expect(api.remote, isNotEmpty);
  });

  testWidgets(
    '[REQ-DOC-005] web Primer delete asks confirm then removes the household file',
    (tester) async {
      final api = FakeHouseholdFileApi();
      final boot = HouseholdWebBootstrap(fileApi: api);
      addTearDown(boot.db.close);
      await tester.pumpWidget(
        MaterialApp(home: PrimerProductoHome(controller: boot.primer)),
      );
      await tester.tap(find.text('Add local PDF'));
      await tester.pumpAndSettle();
      expect(api.remote, isNotEmpty);
      await tester.ensureVisible(find.text('Delete household file'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete household file'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm delete'), findsOneWidget);
      expect(api.remote, isNotEmpty);
      await tester.tap(find.text('Confirm delete'));
      await tester.pumpAndSettle();
      expect(api.remote, isEmpty);
    },
  );

  testWidgets(
    '[REQ-DOC-005] web Documents delete asks confirm then removes the household file',
    (tester) async {
      final api = FakeHouseholdFileApi();
      final boot = HouseholdWebBootstrap(fileApi: api);
      addTearDown(boot.db.close);
      await boot.primer.addLocalDoc(sizeBytes: 20);
      expect(api.remote, isNotEmpty);
      await tester.pumpWidget(
        MaterialApp(
          home: HouseholdWebDocumentsHome(zip: boot.zip, files: boot.webFiles),
        ),
      );
      await tester.tap(find.text('Delete household file'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm delete'), findsOneWidget);
      expect(api.remote, isNotEmpty);
      await tester.tap(find.text('Confirm delete'));
      await tester.pumpAndSettle();
      expect(api.remote, isEmpty);
    },
  );

  test('[REQ-WEB-001] web Primer delete keeps the file when the browser is offline', () async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    boot.webFiles.online = false;
    await boot.primer.deleteHouseholdFile();
    expect(api.remote, isNotEmpty);
    expect(boot.primer.lastDocId, isNotNull);
  });

  testWidgets(
    '[REQ-DOC-005] web Documents delete works after a phone upload and reload',
    (tester) async {
      final api = FakeHouseholdFileApi();
      await api.upload(
        id: DocumentId('from-phone'),
        bytes: const [1, 2, 3, 4],
        mimeType: MimeType.pdf,
        petId: PetId('luna'),
      );
      final boot = HouseholdWebBootstrap(fileApi: api);
      addTearDown(boot.db.close);
      await tester.pumpWidget(
        MaterialApp(
          home: HouseholdWebDocumentsHome(zip: boot.zip, files: boot.webFiles),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete household file'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm delete'), findsOneWidget);
      await tester.tap(find.text('Confirm delete'));
      await tester.pumpAndSettle();
      expect(api.remote, isEmpty);
    },
  );

  testWidgets('[REQ-DOC-003] web Documents ZIP packs household files with internet', (
    tester,
  ) async {
    final api = FakeHouseholdFileApi();
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.primer.addLocalDoc(sizeBytes: 20);
    expect(api.remote, isNotEmpty);
    expect(boot.zip, isA<HouseholdWebZipExporter>());
    final zip = await boot.zip.exportHousehold();
    expect(zip, isNotNull);
    expect(zip, isNotEmpty);
  });

  test('[REQ-WEB-001] web bootstrap constructor stays within 60 lines', () {
    final src = File('lib/app_bootstrap.dart').readAsStringSync();
    final start = src.indexOf('HouseholdWebBootstrap({');
    expect(start, greaterThan(0));
    final brace = src.indexOf('{', src.indexOf(')', start));
    var depth = 0;
    var end = brace;
    for (var i = brace; i < src.length; i++) {
      if (src[i] == '{') depth++;
      if (src[i] == '}') {
        depth--;
        if (depth == 0) {
          end = i;
          break;
        }
      }
    }
    expect(src.substring(start, end + 1).split('\n').length, lessThanOrEqualTo(60));
  });

  testWidgets(
    '[REQ-DOC-005] web Documents delete removes the caregiver-selected file',
    (tester) async {
      final api = FakeHouseholdFileApi();
      await api.upload(
        id: DocumentId('keep-me'),
        bytes: const [1, 2, 3, 4],
        mimeType: MimeType.pdf,
        petId: PetId('luna'),
      );
      await api.upload(
        id: DocumentId('drop-me'),
        bytes: const [5, 6, 7, 8],
        mimeType: MimeType.pdf,
        petId: PetId('luna'),
      );
      final boot = HouseholdWebBootstrap(fileApi: api);
      addTearDown(boot.db.close);
      await tester.pumpWidget(
        MaterialApp(
          home: HouseholdWebDocumentsHome(zip: boot.zip, files: boot.webFiles),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete drop-me'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm delete'), findsOneWidget);
      await tester.tap(find.text('Confirm delete'));
      await tester.pumpAndSettle();
      expect(api.remote.containsKey('drop-me'), isFalse);
      expect(api.remote.containsKey('keep-me'), isTrue);
    },
  );

  test('[REQ-DOC-005] web Salud vault lists a health file uploaded on another device',
      () async {
    final api = FakeHouseholdFileApi();
    await api.upload(
      id: DocumentId('health-remote'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
      kind: LocalDocKind.health,
    );
    final boot = HouseholdWebBootstrap(fileApi: api);
    addTearDown(boot.db.close);
    await boot.applyCatalogLimits();
    boot.salud.selectedPetId = PetId('luna');
    expect(
      boot.salud.healthVault().map((d) => d.id.value),
      contains('health-remote'),
    );
    expect(boot.webFiles.hasDurableCopy(DocumentId('health-remote')), isFalse);
  });
}
