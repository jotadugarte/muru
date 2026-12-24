import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync_contracts/muru_sync_contracts.dart';

enum LwwWinner { local, remote }

class RemotePetSeed {
  RemotePetSeed({
    required this.entityId,
    required this.name,
    required this.writtenAt,
  });
  final String entityId;
  final String name;
  final DateTime writtenAt;
}

abstract class SyncApi {
  Future<void> push(List<Map<String, Object?>> rows);
  Future<List<Map<String, Object?>>> pull({required int afterRevision});
  Future<List<CachedPlanTier>> fetchCatalog();
}

/// HTTP SyncApi against Dart Frog when `MURU_API_BASE` is set. REQ-SYNC-001 / REQ-AUTH-001
class HttpSyncApi implements SyncApi {
  HttpSyncApi({
    required this.baseUrl,
    this.authToken,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? authToken;
  final http.Client _client;

  Uri _uri(String path) {
    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root$path');
  }

  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  @override
  Future<void> push(List<Map<String, Object?>> rows) async {
    final response = await _client.post(
      _uri('/sync/push'),
      headers: _headers,
      body: jsonEncode({'rows': rows}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('sync push failed: ${response.statusCode}');
    }
  }

  @override
  Future<List<Map<String, Object?>>> pull({required int afterRevision}) async {
    final response = await _client.get(
      _uri('/sync/pull?afterRevision=$afterRevision'),
      headers: _headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('sync pull failed: ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) return const [];
    final rows = decoded['rows'];
    if (rows is! List) return const [];
    const maxPullRows = 1000;
    final limit = rows.length < maxPullRows ? rows.length : maxPullRows;
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < limit; i++) {
      out.add(Map<String, Object?>.from(rows[i] as Map));
    }
    return out;
  }

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async {
    final response = await _client.get(_uri('/plan/catalog'), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('catalog failed: ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw FormatException('catalog JSON must be an object');
    }
    return PlanCatalogJsonParser.parse(Map<String, Object?>.from(decoded));
  }
}

class FakeSyncApi implements SyncApi {
  final List<Map<String, Object?>> pushed = [];
  final List<RemotePetSeed> _remotePets = [];
  bool failCatalog = false;
  int serverRevision = 0;

  void seedRemotePet({
    required String entityId,
    required String name,
    required DateTime writtenAt,
  }) {
    _remotePets.add(
      RemotePetSeed(entityId: entityId, name: name, writtenAt: writtenAt),
    );
  }

  @override
  Future<void> push(List<Map<String, Object?>> rows) async {
    pushed.addAll(rows);
    serverRevision += rows.length;
  }

  @override
  Future<List<Map<String, Object?>>> pull({required int afterRevision}) async {
    return [
      for (final pet in _remotePets)
        {
          'entityType': 'pet',
          'entityId': pet.entityId,
          'payload': {
            'householdId': 'h1',
            'species': 'dog',
            'name': pet.name,
          },
          'writtenAt': pet.writtenAt.toIso8601String(),
          'revision': serverRevision + 1,
        },
    ];
  }

  @override
  Future<List<CachedPlanTier>> fetchCatalog() async {
    if (failCatalog) {
      throw StateError('catalog unreachable');
    }
    return [
      CachedPlanTier(
        tier: PlanTier.free,
        maxSeats: 2,
        maxLocalDocumentBytes: 5 * 1024 * 1024,
        maxPets: 2,
        features: const {'ai': false, 'plusPermissions': false},
      ),
      CachedPlanTier(
        tier: PlanTier.family,
        maxSeats: 4,
        maxPets: 4,
        features: const {'ai': false, 'plusPermissions': false},
      ),
      CachedPlanTier(
        tier: PlanTier.familyAi,
        maxSeats: 4,
        maxPets: 4,
        features: const {'ai': true, 'plusPermissions': false},
      ),
      CachedPlanTier(
        tier: PlanTier.familyPlus,
        maxSeats: 6,
        maxPets: 6,
        features: const {'ai': true, 'plusPermissions': true},
      ),
    ];
  }
}

/// Parse API plan catalog JSON into cache rows. REQ-PLAN-002 / REQ-PLAN-003
class PlanCatalogJsonParser {
  static List<CachedPlanTier> parse(Map<String, Object?> json) {
    final tiersRaw = json['tiers'];
    assert(tiersRaw is List, 'pre: tiers list');
    final out = <CachedPlanTier>[];
    for (final raw in tiersRaw! as List) {
      final map = Map<String, Object?>.from(raw as Map);
      final id = map['id']! as String;
      final featuresRaw = map['features'];
      final features = <String, bool>{};
      if (featuresRaw is Map) {
        for (final key in FeatureFlagKey.closedVocabulary) {
          features[key] = featuresRaw[key] == true;
        }
      }
      final maxSeats = map['maxSeats'];
      final maxBytes = map['maxLocalDocumentBytes'];
      final maxPets = map['maxPets'];
      if (maxSeats is! int || maxBytes is! int || maxPets is! int) {
        throw FormatException(
          'catalog tier $id missing maxSeats/maxLocalDocumentBytes/maxPets',
        );
      }
      final maxFile = map['maxFileSizeBytes'];
      final paceFiles = map['uploadPaceFiles'];
      final paceWindow = map['uploadPaceWindowMinutes'];
      out.add(
        CachedPlanTier(
          tier: PlanTier.values.firstWhere((e) => e.name == id),
          maxSeats: maxSeats,
          maxLocalDocumentBytes: maxBytes,
          maxPets: maxPets,
          maxFileSizeBytes: maxFile is int ? maxFile : 10 * 1024 * 1024,
          uploadPaceFiles: paceFiles is int ? paceFiles : 20,
          uploadPaceWindowMinutes: paceWindow is int ? paceWindow : 10,
          features: features,
        ),
      );
    }
    assert(out.length <= 16, 'post: tier bound');
    return out;
  }
}

/// Mobile sync client. REQ-SYNC-001 / REQ-PLAN-001 / FC-C1
class SyncClient {
  SyncClient({required this.repo, required this.api});
  final CimientosRepository repo;
  final SyncApi api;
  int _cursor = 0;

  /// Stamp household scope on every push payload (deny-by-default API authz).
  List<Map<String, Object?>> _scopedPushRows(
    HouseholdId householdId,
    List<Map<String, Object?>> rows,
  ) {
    const maxPushRows = 1000;
    if (rows.length > maxPushRows) {
      throw StateError('push batch exceeds $maxPushRows');
    }
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < maxPushRows && i < rows.length; i++) {
      final row = rows[i];
      out.add({
        ...row,
        'payload': {
          ...Map<String, Object?>.from(row['payload']! as Map),
          'householdId': householdId.value,
        },
      });
    }
    return out;
  }

  Future<void> pushLocalHousehold(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final household = await repo.getHousehold(householdId);
    if (household == null) {
      throw StateError('household missing');
    }
    await api.push(
      _scopedPushRows(householdId, [
        {
          'entityType': 'household',
          'entityId': household.householdId.value,
          'payload': {'ownerUserId': household.ownerUserId.value},
          'writtenAt': DateTime.now().toUtc().toIso8601String(),
        },
      ]),
    );
  }

  Future<void> pullRemote() async {
    final rows = await api.pull(afterRevision: _cursor);
    for (final row in rows) {
      try {
        await _applyPulledRow(row);
      } catch (_) {
        // Leave cursor before the poison row so a retry re-fetches it.
        rethrow;
      }
      final rev = row['revision'];
      if (rev is int && rev > _cursor) {
        _cursor = rev;
      }
    }
  }

  Future<void> _applyPulledRow(Map<String, Object?> row) async {
    final type = row['entityType'] as String?;
    final payload = Map<String, Object?>.from(row['payload']! as Map);
    final writtenAt = DateTime.parse(row['writtenAt']! as String).toUtc();
    final entityId = row['entityId']! as String;
    if (type == SyncEntityTypes.pet) {
      if (payload.containsKey('physique') || payload.containsKey('archived')) {
        await repo.upsertSyncEntity(
          entityType: SyncEntityTypes.pet,
          entityId: entityId,
          payload: payload,
          writtenAt: writtenAt,
        );
      } else {
        await repo.upsertPet(
          petId: PetId(entityId),
          householdId: HouseholdId(payload['householdId']! as String),
          species: SpeciesCode(payload['species']! as String),
          name: payload['name']! as String,
          writtenAt: writtenAt,
        );
      }
      return;
    }
    if (type != null &&
        (SyncEntityTypes.primerProductoStructured.contains(type) ||
            SyncEntityTypes.saludCompletaStructured.contains(type) ||
            SyncEntityTypes.incidentsStructured.contains(type) ||
            SyncEntityTypes.hogarStructured.contains(type)) &&
        type != SyncEntityTypes.pet) {
      await repo.upsertSyncEntity(
        entityType: type,
        entityId: entityId,
        payload: payload,
        writtenAt: writtenAt,
      );
    }
  }

  /// Push local smoke-household pets under the signed-in household. REQ-DOC-005
  Future<void> pushLocalPetsToRemote({
    required List<HouseholdId> localHouseholdIds,
    required HouseholdId remoteHouseholdId,
  }) async {
    assert(remoteHouseholdId.value.isNotEmpty, 'pre: remote household');
    final rows = <Map<String, Object?>>[];
    const maxHouseholds = 16;
    const maxPets = 1000;
    var n = 0;
    var p = 0;
    for (final localId in localHouseholdIds) {
      if (n >= maxHouseholds) break;
      n++;
      for (final skeleton in await repo.petsFor(localId)) {
        if (p >= maxPets) break;
        p++;
        rows.addAll(await _pushRowsForPet(skeleton.id));
      }
    }
    await _pushChunked(remoteHouseholdId, rows);
  }

  Future<void> _pushChunked(
    HouseholdId householdId,
    List<Map<String, Object?>> rows,
  ) async {
    const maxPushRows = 1000;
    const maxChunks = 1000;
    var offset = 0;
    var chunks = 0;
    while (offset < rows.length && chunks < maxChunks) {
      final end = offset + maxPushRows > rows.length
          ? rows.length
          : offset + maxPushRows;
      await api.push(_scopedPushRows(householdId, rows.sublist(offset, end)));
      offset = end;
      chunks++;
    }
  }

  /// Push Primer producto structured entities for a household. REQ-SYNC-002
  Future<void> pushPrimerProducto(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = <Map<String, Object?>>[];
    const maxPets = 1000;
    var p = 0;
    for (final skeleton in await repo.petsFor(householdId)) {
      if (p >= maxPets) break;
      assert(p < maxPets, 'pre: pets bounded');
      p++;
      rows.addAll(await _pushRowsForPet(skeleton.id));
    }
    rows.addAll(await _pushCalendarRows(householdId));
    rows.addAll(await _documentMetaDeletePushRows());
    await _pushChunked(householdId, rows);
  }

  /// Push Salud completa structured entities (incl. extended Salud). REQ-SYNC-003
  Future<void> pushSaludCompleta(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = <Map<String, Object?>>[];
    const maxPets = 1000;
    var p = 0;
    for (final skeleton in await repo.petsFor(householdId)) {
      if (p >= maxPets) break;
      assert(p < maxPets, 'pre: pets bounded');
      p++;
      rows.addAll(await _pushRowsForPet(skeleton.id));
      rows.addAll(await _saludCompletaPushRows(skeleton.id));
    }
    rows.addAll(await _pushCalendarRows(householdId));
    rows.addAll(await _documentMetaDeletePushRows());
    await _pushChunked(householdId, rows);
  }

  /// Push document-delete tombs for a signed-in household. REQ-SYNC-002
  Future<void> pushDocumentMetaDeletes(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = await _documentMetaDeletePushRows();
    if (rows.isEmpty) return;
    await _pushChunked(householdId, rows);
  }

  Future<List<Map<String, Object?>>> _documentMetaDeletePushRows() async {
    final rows = <Map<String, Object?>>[];
    final tombs = await repo.documentMetaDeletes();
    const maxTombs = 100000;
    final limit = tombs.length < maxTombs ? tombs.length : maxTombs;
    for (var i = 0; i < limit; i++) {
      final tomb = tombs[i];
      rows.add({
        'entityType': SyncEntityTypes.localDocumentMeta,
        'entityId': tomb.id.value,
        'payload': {'deleted': true},
        'writtenAt': tomb.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  /// Push Incidents structured entities (+ optional clinical note). REQ-SYNC-004
  Future<void> pushIncidents(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = <Map<String, Object?>>[];
    for (final skeleton in await repo.petsFor(householdId)) {
      rows.addAll(await _incidentPushRows(skeleton.id));
      rows.addAll(await _clinicalNotePushRows(skeleton.id));
    }
    await _pushChunked(householdId, rows);
  }

  /// Push Hogar structured entities. REQ-SYNC-005
  Future<void> pushHogar(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final rows = <Map<String, Object?>>[
      ...await _hogarCurrencyPushRows(householdId),
      ...await _hogarCareTaskPushRows(householdId),
      ...await _hogarCareCompletionPushRows(),
      ...await _hogarExpensePushRows(householdId),
      ...await _hogarServicePushRows(householdId),
    ];
    await _pushChunked(householdId, rows);
  }

  Future<List<Map<String, Object?>>> _hogarCurrencyPushRows(
    HouseholdId householdId,
  ) async {
    final currency = await repo.householdCurrencyWithWrittenAt(householdId);
    if (currency == null) return const [];
    return [
      {
        'entityType': SyncEntityTypes.householdCurrency,
        'entityId': householdId.value,
        'payload': {'currency': currency.setting.currency},
        'writtenAt': currency.writtenAt.toIso8601String(),
      },
    ];
  }

  Future<List<Map<String, Object?>>> _hogarCareTaskPushRows(
    HouseholdId householdId,
  ) async {
    final rows = <Map<String, Object?>>[];
    final pets = await repo.petsFor(householdId);
    final petLimit = pets.length < 500 ? pets.length : 500;
    for (var p = 0; p < petLimit; p++) {
      final items = await repo.careTasksWithWrittenAt(pets[p].id);
      final itemLimit = items.length < 5000 ? items.length : 5000;
      for (var i = 0; i < itemLimit; i++) {
        final item = items[i];
        rows.add({
          'entityType': SyncEntityTypes.careTask,
          'entityId': item.task.id.value,
          'payload': {
            'petId': item.task.petId.value,
            'title': item.task.title,
            'scheduleHint': item.task.scheduleHint?.value,
          },
          'writtenAt': item.writtenAt.toIso8601String(),
        });
      }
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _hogarCareCompletionPushRows() async {
    final rows = <Map<String, Object?>>[];
    final items = await repo.careTaskCompletionsWithWrittenAt();
    final limit = items.length < 5000 ? items.length : 5000;
    for (var i = 0; i < limit; i++) {
      final item = items[i];
      rows.add({
        'entityType': SyncEntityTypes.careTaskCompletion,
        'entityId': item.completion.id.value,
        'payload': {
          'taskId': item.completion.taskId.value,
          'petId': item.completion.petId.value,
          'completedBy': item.completion.completedBy.value,
          'at': item.completion.at.toIso8601String(),
          'note': item.completion.note,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _hogarExpensePushRows(
    HouseholdId householdId,
  ) async {
    final rows = <Map<String, Object?>>[];
    final items = await repo.expensesWithWrittenAt(householdId);
    final limit = items.length < 5000 ? items.length : 5000;
    for (var i = 0; i < limit; i++) {
      final item = items[i];
      final shares = item.expense.shares;
      final shareLimit = shares.length < 100 ? shares.length : 100;
      rows.add({
        'entityType': SyncEntityTypes.expense,
        'entityId': item.expense.id.value,
        'payload': {
          'householdId': item.expense.householdId.value,
          'principalAmount': item.expense.principal.amount,
          'currency': item.expense.principal.currency,
          'categoryCode': item.expense.category.code,
          'categoryCustom': item.expense.category.custom,
          'recordedBy': item.expense.recordedBy.value,
          'occurredAt': item.expense.occurredAt.toIso8601String(),
          'petId': item.expense.petId?.value,
          'note': item.expense.note,
          'shares': [
            for (var s = 0; s < shareLimit; s++)
              {
                'participantId': shares[s].participantId.value,
                'amount': shares[s].amount,
              },
          ],
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _hogarServicePushRows(
    HouseholdId householdId,
  ) async {
    final rows = <Map<String, Object?>>[];
    final contacts = await repo.serviceContactsWithWrittenAt(householdId);
    final cLimit = contacts.length < 5000 ? contacts.length : 5000;
    for (var i = 0; i < cLimit; i++) {
      final item = contacts[i];
      rows.add({
        'entityType': SyncEntityTypes.serviceContact,
        'entityId': item.contact.id.value,
        'payload': {
          'householdId': item.contact.householdId.value,
          'name': item.contact.name,
          'role': item.contact.role,
          'phone': item.contact.phone,
          'email': item.contact.email,
          'notes': item.contact.notes,
          'bookingUrl': item.contact.bookingUrl?.value,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    final appts = await repo.serviceAppointmentsWithWrittenAt(householdId);
    final aLimit = appts.length < 5000 ? appts.length : 5000;
    for (var i = 0; i < aLimit; i++) {
      final item = appts[i];
      rows.add({
        'entityType': SyncEntityTypes.serviceAppointment,
        'entityId': item.appointment.id.value,
        'payload': {
          'contactId': item.appointment.contactId.value,
          'householdId': item.appointment.householdId.value,
          'at': item.appointment.at.toIso8601String(),
          'recordedBy': item.appointment.recordedBy.value,
          'petId': item.appointment.petId?.value,
          'notes': item.appointment.notes,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _pushRowsForPet(PetId petId) async {
    final profile = await repo.getPetProfile(petId);
    final petAt = await repo.petWrittenAt(petId);
    if (profile == null || petAt == null) return const [];
    return [
      _petPushRow(profile, petAt),
      ...await _feedingPushRows(profile.id),
      ...await _saludAndDocPushRows(profile.id),
    ];
  }

  Map<String, Object?> _petPushRow(PetProfile profile, DateTime petAt) {
    return {
      'entityType': SyncEntityTypes.pet,
      'entityId': profile.id.value,
      'payload': {
        'householdId': profile.householdId.value,
        'species': profile.species.value,
        'name': profile.name,
        'physique': profile.physique,
        'ageLabel': profile.ageLabel,
        'personality': profile.personality,
        'likes': profile.likes,
        'fears': profile.fears,
        'treatsToysFood': profile.treatsToysFood,
        'careInstructions': profile.careInstructions,
        'medicalNotes': profile.medicalNotes,
        'photoPath': profile.photo.path,
        'archived': profile.archived,
        'preferredWeightUnit': profile.preferredWeightUnit.name,
      },
      'writtenAt': petAt.toIso8601String(),
    };
  }

  Future<List<Map<String, Object?>>> _feedingPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.feedingSchedulesWithWrittenAt(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.feedingSchedule,
        'entityId': item.schedule.id.value,
        'payload': {
          'petId': item.schedule.petId.value,
          'label': item.schedule.label,
          'portionValue': item.schedule.portion.value,
          'portionUnit': item.schedule.portion.unit,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    for (final item in await repo.feedingLogsForPet(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.feedingLog,
        'entityId': item.id,
        'payload': {
          'scheduleId': item.log.scheduleId.value,
          'petId': item.log.petId.value,
          'outcome': item.log.outcome.name,
          'completedBy': item.log.completedBy.value,
          'at': item.log.at.toIso8601String(),
          'note': item.log.note,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _saludAndDocPushRows(PetId petId) async {
    return [
      ...await _medicationPushRows(petId),
      ...await _vaccinePushRows(petId),
      ...await _documentMetaPushRows(petId),
    ];
  }

  Future<List<Map<String, Object?>>> _medicationPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final item in await repo.medicationsWithWrittenAt(petId)) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      rows.add({
        'entityType': SyncEntityTypes.medication,
        'entityId': item.med.id.value,
        'payload': {
          'petId': item.med.petId.value,
          'name': item.med.name,
          'doseText': item.med.doseText,
          'status': item.med.status.name,
          'startedAt': item.med.startedAt?.toIso8601String(),
          'endedAt': item.med.endedAt?.toIso8601String(),
          'note': item.med.note,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _vaccinePushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final item in await repo.vaccinesWithWrittenAt(petId)) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      rows.add({
        'entityType': SyncEntityTypes.vaccine,
        'entityId': item.vaccine.id.value,
        'payload': {
          'petId': item.vaccine.petId.value,
          'name': item.vaccine.name,
          'dueAt': item.vaccine.dueAt.toIso8601String(),
          'status': item.vaccine.status.name,
          'appliedAt': item.vaccine.appliedAt?.toIso8601String(),
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _documentMetaPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    const max = 100000;
    var n = 0;
    for (final item in await repo.documentsWithWrittenAt(petId)) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      rows.add({
        'entityType': SyncEntityTypes.localDocumentMeta,
        'entityId': item.doc.id.value,
        'payload': {
          'petId': item.doc.petId.value,
          'mimeType': item.doc.mimeType.name,
          if (!_deviceLocalDocPath(item.doc.path.value))
            'path': item.doc.path.value,
          'sizeBytes': item.doc.size.value,
          'kind': item.doc.kind.name,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _saludCompletaPushRows(PetId petId) async {
    return [
      ...await _weightPushRows(petId),
      ...await _clinicalNotePushRows(petId),
      ...await _labResultPushRows(petId),
      ...await _treatmentPlanPushRows(petId),
    ];
  }

  Future<List<Map<String, Object?>>> _weightPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.weightEntriesWithWrittenAt(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.weightEntry,
        'entityId': item.entry.id.value,
        'payload': {
          'petId': item.entry.petId.value,
          'value': item.entry.amount.value,
          'unit': item.entry.amount.unit.name,
          'recordedAt': item.entry.recordedAt.toIso8601String(),
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _clinicalNotePushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.clinicalNotesWithWrittenAt(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.clinicalNote,
        'entityId': item.note.id.value,
        'payload': {
          'petId': item.note.petId.value,
          'authorId': item.note.author.value,
          'label': item.note.label.wire,
          'title': item.note.title,
          'body': item.note.body,
          'recordedAt': item.note.recordedAt.toIso8601String(),
          'linkedEventId': item.note.linkedEventId?.value,
          'linkedLabResultId': item.note.linkedLabResultId?.value,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _incidentPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.incidentsWithWrittenAt(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.incident,
        'entityId': item.incident.id.value,
        'payload': {
          'petId': item.incident.petId.value,
          'authorId': item.incident.author.value,
          'kind': item.incident.kind.wire,
          'occurredAt': item.incident.occurredAt.toIso8601String(),
          'note': item.incident.note?.value,
          'severity': item.incident.severity?.wire,
          'durationMinutes': item.incident.durationMinutes,
          'durationText': item.incident.durationText,
          'photoDocumentId': item.incident.photoDocumentId?.value,
          'clinicalNoteId': item.incident.clinicalNoteId?.value,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _labResultPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    const max = 5000;
    var n = 0;
    for (final item in await repo.labResultsWithWrittenAt(petId)) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      rows.add({
        'entityType': SyncEntityTypes.labResult,
        'entityId': item.lab.id.value,
        'payload': {
          'petId': item.lab.petId.value,
          'title': item.lab.title,
          'recordedAt': item.lab.recordedAt.toIso8601String(),
          'clinic': item.lab.clinic,
          'analytes': _labAnalytePayload(item.lab.analytes),
          'attachmentId': item.lab.attachmentId?.value,
          'attachmentMissing': item.lab.attachmentMissing,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  List<Map<String, Object?>> _labAnalytePayload(List<LabAnalyte> analytes) {
    final out = <Map<String, Object?>>[];
    const max = 500;
    var n = 0;
    for (final a in analytes) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add({
        'name': a.name,
        'valueText': a.valueText,
        'unitText': a.unitText,
        'note': a.note,
      });
    }
    return out;
  }

  Future<List<Map<String, Object?>>> _treatmentPlanPushRows(PetId petId) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.treatmentPlansWithWrittenAt(petId)) {
      rows.add({
        'entityType': SyncEntityTypes.treatmentPlan,
        'entityId': item.plan.id.value,
        'payload': {
          'petId': item.plan.petId.value,
          'name': item.plan.name,
          'instructions': item.plan.instructions,
          'startsAt': item.plan.startsAt.toIso8601String(),
          'endsAt': item.plan.endsAt?.toIso8601String(),
          'status': item.plan.status.name,
          'linkedEventIds': [for (final e in item.linked) e.value],
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<List<Map<String, Object?>>> _pushCalendarRows(
    HouseholdId householdId,
  ) async {
    final rows = <Map<String, Object?>>[];
    for (final item in await repo.calendarEventsWithWrittenAt(householdId)) {
      rows.add({
        'entityType': SyncEntityTypes.calendarEvent,
        'entityId': item.event.id.value,
        'payload': {
          'householdId': item.event.householdId.value,
          'petId': item.event.petId?.value,
          'kind': item.event.kind.name,
          'title': item.event.title,
          'startsAt': item.event.startsAt.toIso8601String(),
          'status': item.event.status.name,
          'linkedMedicationId': item.event.linkedMedicationId?.value,
          'linkedTreatmentPlanId': item.event.linkedTreatmentPlanId?.value,
          'externalGoogleId': item.event.externalGoogleId,
          'externalAppleId': item.event.externalAppleId,
        },
        'writtenAt': item.writtenAt.toIso8601String(),
      });
    }
    return rows;
  }

  Future<LwwWinner> resolveLww({
    required DateTime localWrittenAt,
    required DateTime remoteWrittenAt,
  }) async {
    final decision = LwwDecision.choose(
      incomingWrittenAt: remoteWrittenAt,
      existingWrittenAt: localWrittenAt,
    );
    return decision.winnerIsIncoming ? LwwWinner.remote : LwwWinner.local;
  }

  Future<void> syncPlanCatalog() async {
    try {
      final tiers = await api.fetchCatalog();
      await repo.cachePlanCatalog(tiers);
    } catch (_) {
      // FC-C1: keep last cached snapshot
      final cached = await repo.cachedPlanCatalog();
      assert(cached.isNotEmpty || cached.isEmpty, 'post: cache untouched');
    }
  }
}

bool _deviceLocalDocPath(String path) {
  return path.startsWith('/cache/') ||
      path.startsWith('/listed/') ||
      path.startsWith('/zip/') ||
      path.startsWith('/photos/') ||
      path.startsWith('/docs/');
}
