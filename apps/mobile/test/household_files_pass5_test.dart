import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_mobile/document_backup_export_flow.dart';
import 'package:muru_mobile/household_file_sync.dart';
import 'package:muru_mobile/household_screen_files.dart';
import 'package:muru_mobile/http_household_file_api.dart';
import 'package:muru_mobile/l10n/app_localizations.dart';
import 'package:muru_mobile/salud_completa_flow.dart';

class _StatusClient extends http.BaseClient {
  _StatusClient(this.status);
  final int status;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{"error":"upload_pace"}')),
      status,
    );
  }
}

HouseholdFileMobileClient _client(HouseholdFileApi api) {
  return HouseholdFileMobileClient(
    api: api,
    store: LocalDocumentStore(limit: StorageBytes(10 * 1024 * 1024)),
    upload: HouseholdDocumentUpload(
      maxFileSizeBytes: StorageBytes(10 * 1024 * 1024),
      heicConverter: FakeHeicConverter(jpegBytes: const [1, 2, 3]),
    ),
  );
}

void main() {
  test('[REQ-DOC-007] HTTP upload 429 is a pace wait, not a retryable failure', () async {
    final api = HttpHouseholdFileApi(
      baseUrl: 'https://example.test',
      client: _StatusClient(429),
    );
    final files = _client(api);
    await files.add(
      id: DocumentId('pace-1'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    expect(files.pendingUploads, isEmpty);
    expect(files.warning, contains('Wait'));
  });

  test('[REQ-DOC-005] refreshListed drops a file deleted on another device', () async {
    final api = FakeHouseholdFileApi();
    final files = _client(api);
    await files.add(
      id: DocumentId('keep-phone'),
      petId: PetId('luna'),
      mimeType: MimeType.pdf,
      bytes: const [1, 2, 3, 4],
      kind: LocalDocKind.petDocument,
    );
    await api.upload(
      id: DocumentId('gone-phone'),
      bytes: const [5, 6, 7, 8],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    await files.refreshListed();
    expect(files.localBytes(DocumentId('gone-phone')), isNotNull);
    api.remote.remove('gone-phone');
    api.remotePets.remove('gone-phone');
    await files.refreshListed();
    expect(files.localBytes(DocumentId('gone-phone')), isNull);
    expect(files.localBytes(DocumentId('keep-phone')), isNotNull);
  });

  testWidgets('[REQ-DOC-005] Documents refreshes household files when opened', (tester) async {
    final api = FakeHouseholdFileApi();
    final files = _client(api);
    await api.upload(
      id: DocumentId('opened-doc'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
    );
    final backup = DocumentBackupExportController(
      documentStore: files.store,
      actor: ParticipantId('p-docs'),
      householdParticipants: [ParticipantId('p-docs')],
      fileExists: (_) => false,
      bytesForPath: (_) => const [],
      share: (bytes, name) async => ShareOutcome.shared,
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DocumentsBackupHome(controller: backup),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      files.store.allLocalDocuments().map((d) => d.id.value),
      contains('opened-doc'),
    );
  });

  testWidgets('[REQ-DOC-005] Salud refreshes household files when opened', (tester) async {
    final db = MuruDatabase.memory();
    addTearDown(db.close);
    final api = FakeHouseholdFileApi();
    final files = _client(api);
    await api.upload(
      id: DocumentId('opened-health'),
      bytes: const [0x25, 0x50, 0x44, 0x46],
      mimeType: MimeType.pdf,
      petId: PetId('luna'),
      kind: LocalDocKind.health,
    );
    final controller = SaludCompletaController(
      repo: CimientosRepository(db),
      documentStore: files.store,
      roster: PetRoster(householdId: HouseholdId('h-sc'), maxActivePets: 4),
      actor: ParticipantId('p-sc'),
      householdFiles: MobileHouseholdScreenFiles(files),
    );
    await tester.pumpWidget(
      MaterialApp(home: SaludCompletaHome(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(
      files.store.healthVaultFor(PetId('luna')).map((d) => d.id.value),
      contains('opened-health'),
    );
  });

  test('[REQ-DOC-005] changed domain loops hard-break in release', () {
    final zip = File('../../packages/muru_domain/lib/src/document_zip_builder.dart')
        .readAsStringSync();
    expect(zip, contains('if (n >= max) break;'));
    expect(zip, contains('if (i >= max) break;'));
    final labs = File('../../packages/muru_domain/lib/src/lab_result.dart')
        .readAsStringSync();
    expect(labs, contains('if (n >= max) break;'));
    final docs =
        File('../../packages/muru_domain/lib/src/local_document.dart')
            .readAsStringSync();
    final start = docs.indexOf('StorageBytes get totalBytes');
    expect(docs.substring(start, start + 280), contains('if (n >= max) break;'));
    final export =
        File('lib/document_backup_export_flow.dart').readAsStringSync();
    final can = export.indexOf('bool get canExport');
    expect(export.substring(can, can + 280), contains('if (i >= max) break;'));
  });

  test('[REQ-DOC-005] Primer and Salud builders stay within 60 lines', () {
    int linesOf(String src, String marker) {
      final start = src.indexOf(marker);
      expect(start, greaterThan(0));
      final brace = src.indexOf('{', start);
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
      return src.substring(start, end + 1).split('\n').length;
    }

    expect(
      linesOf(
        File('lib/primer_producto_flow.dart').readAsStringSync(),
        'Widget build(BuildContext context) {\n    final c = widget.controller;',
      ),
      lessThanOrEqualTo(60),
    );
    expect(
      linesOf(
        File('lib/salud_completa_flow.dart').readAsStringSync(),
        'Widget build(BuildContext context) {\n    final c = widget.controller;',
      ),
      lessThanOrEqualTo(60),
    );
  });
}
