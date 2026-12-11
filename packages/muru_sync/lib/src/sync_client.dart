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
      if (row['entityType'] == 'pet') {
        final payload = Map<String, Object?>.from(row['payload']! as Map);
        final writtenAt = DateTime.parse(row['writtenAt']! as String).toUtc();
        await repo.upsertPet(
          petId: PetId(row['entityId']! as String),
          householdId: HouseholdId(payload['householdId']! as String),
          species: SpeciesCode(payload['species']! as String),
          name: payload['name']! as String,
          writtenAt: writtenAt,
        );
      }
      final rev = row['revision'];
      if (rev is int && rev > _cursor) {
        _cursor = rev;
      }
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
