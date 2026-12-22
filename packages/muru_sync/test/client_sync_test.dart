import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:muru_sync/muru_sync.dart';
import 'package:test/test.dart';

/// REQ-SYNC-001, REQ-PLAN-001 / FC-C1
void main() {
  late MuruDatabase db;
  late CimientosRepository repo;
  late FakeSyncApi api;
  late SyncClient client;

  setUp(() async {
    db = MuruDatabase.memory();
    repo = CimientosRepository(db);
    api = FakeSyncApi();
    client = SyncClient(repo: repo, api: api);
  });

  tearDown(() async {
    await db.close();
  });

  test('push then pull converges deltas [REQ-SYNC-001]', () async {
    await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('a@b.co'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await client.pushLocalHousehold(HouseholdId('h1'));
    expect(api.pushed, isNotEmpty);

    api.seedRemotePet(
      entityId: 'pet-remote',
      name: 'Nube',
      writtenAt: DateTime.utc(2026, 2, 1),
    );
    await client.pullRemote();
    final pets = await repo.petsFor(HouseholdId('h1'));
    expect(pets.any((p) => p.id.value == 'pet-remote'), isTrue);
  });

  test('concurrent edit chooses LWW winner [REQ-SYNC-001]', () async {
    final winner = await client.resolveLww(
      localWrittenAt: DateTime.utc(2026, 1, 1),
      remoteWrittenAt: DateTime.utc(2026, 1, 2),
    );
    expect(winner, LwwWinner.remote);
  });

  test('catalog cache retained when sync fails [FC-C1][REQ-PLAN-001]', () async {
    await repo.cachePlanCatalog([
      CachedPlanTier(tier: PlanTier.free, maxSeats: 2),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ]);
    api.failCatalog = true;
    await client.syncPlanCatalog();
    final cached = await repo.cachedPlanCatalog();
    expect(cached, hasLength(4));
    expect(cached.first.maxSeats, 2);
  });
}
