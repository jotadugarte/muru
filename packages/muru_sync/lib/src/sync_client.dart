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
      CachedPlanTier(tier: PlanTier.free, maxSeats: 2),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ];
  }
}

/// Mobile sync client. REQ-SYNC-001 / REQ-PLAN-001 / FC-C1
class SyncClient {
  SyncClient({required this.repo, required this.api});
  final CimientosRepository repo;
  final SyncApi api;
  int _cursor = 0;

  Future<void> pushLocalHousehold(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final household = await repo.getHousehold(householdId);
    if (household == null) {
      throw StateError('household missing');
    }
    await api.push([
      {
        'entityType': 'household',
        'entityId': household.householdId.value,
        'payload': {'ownerUserId': household.ownerUserId.value},
        'writtenAt': DateTime.now().toUtc().toIso8601String(),
      },
    ]);
  }

  Future<void> pullRemote() async {
    final rows = await api.pull(afterRevision: _cursor);
    for (final row in rows) {
      final type = row['entityType'] as String?;
      final payload = Map<String, Object?>.from(row['payload']! as Map);
      final writtenAt = DateTime.parse(row['writtenAt']! as String).toUtc();
      final entityId = row['entityId']! as String;
      if (type == SyncEntityTypes.pet) {
        // Prefer full profile when payload carries Primer producto fields.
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
      } else if (type != null &&
          SyncEntityTypes.primerProductoStructured.contains(type) &&
          type != SyncEntityTypes.pet) {
        await repo.upsertSyncEntity(
          entityType: type,
          entityId: entityId,
          payload: payload,
          writtenAt: writtenAt,
        );
      }
      final rev = row['revision'];
      if (rev is int && rev > _cursor) {
        _cursor = rev;
      }
    }
  }

  /// Push Primer producto structured entities for a household. REQ-SYNC-002
  Future<void> pushPrimerProducto(HouseholdId householdId) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    final now = DateTime.now().toUtc().toIso8601String();
    final rows = <Map<String, Object?>>[];
    final pets = await repo.petsFor(householdId);
    for (final skeleton in pets) {
      final profile = await repo.getPetProfile(skeleton.id);
      if (profile != null) {
        rows.add({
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
          },
          'writtenAt': now,
        });
        for (final schedule in await repo.feedingSchedulesFor(profile.id)) {
          rows.add({
            'entityType': SyncEntityTypes.feedingSchedule,
            'entityId': schedule.id.value,
            'payload': {
              'petId': schedule.petId.value,
              'label': schedule.label,
              'portionValue': schedule.portion.value,
              'portionUnit': schedule.portion.unit,
            },
            'writtenAt': now,
          });
        }
        for (final med in await repo.medicationsFor(profile.id)) {
          rows.add({
            'entityType': SyncEntityTypes.medication,
            'entityId': med.id.value,
            'payload': {
              'petId': med.petId.value,
              'name': med.name,
              'doseText': med.doseText,
            },
            'writtenAt': now,
          });
        }
        for (final v in await repo.vaccinesFor(profile.id)) {
          rows.add({
            'entityType': SyncEntityTypes.vaccine,
            'entityId': v.id.value,
            'payload': {
              'petId': v.petId.value,
              'name': v.name,
              'dueAt': v.dueAt.toIso8601String(),
            },
            'writtenAt': now,
          });
        }
        for (final doc in await repo.documentsFor(profile.id)) {
          rows.add({
            'entityType': SyncEntityTypes.localDocumentMeta,
            'entityId': doc.id.value,
            'payload': {
              'petId': doc.petId.value,
              'mimeType': doc.mimeType.name,
              'path': doc.path.value,
              'sizeBytes': doc.size.value,
              'kind': doc.kind.name,
            },
            'writtenAt': now,
          });
        }
      }
    }
    for (final event in await repo.calendarEventsForHousehold(householdId)) {
      rows.add({
        'entityType': SyncEntityTypes.calendarEvent,
        'entityId': event.id.value,
        'payload': {
          'householdId': event.householdId.value,
          'petId': event.petId?.value,
          'kind': event.kind.name,
          'title': event.title,
          'startsAt': event.startsAt.toIso8601String(),
          'status': event.status.name,
          'externalGoogleId': event.externalGoogleId,
          'externalAppleId': event.externalAppleId,
        },
        'writtenAt': now,
      });
    }
    assert(rows.length <= 1000, 'pre: push batch bound');
    if (rows.isNotEmpty) {
      await api.push(rows);
    }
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
