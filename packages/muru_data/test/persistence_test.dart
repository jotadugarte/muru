import 'package:muru_data/muru_data.dart';
import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-HOG-001, REQ-USR-001, REQ-PET-001, REQ-PLAN-001 — on-device Drift store
void main() {
  late MuruDatabase db;
  late CimientosRepository repo;

  setUp(() async {
    db = MuruDatabase.memory();
    repo = CimientosRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('persists user, household, owner participante [REQ-HOG-001]', () async {
    final created = await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('owner@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    expect(created.householdId.value, 'h1');
    final loaded = await repo.getHousehold(HouseholdId('h1'));
    expect(loaded, isNotNull);
    expect(loaded!.ownerUserId.value, 'u1');
    final user = await repo.getUser(UserId('u1'));
    expect(user?.email.value, 'owner@muru.app');
  });

  test('persists pet skeleton [REQ-PET-001]', () async {
    await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('owner@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repo.addPet(
      petId: PetId('pet1'),
      householdId: HouseholdId('h1'),
      species: SpeciesCode('dog'),
      name: 'Luna',
    );
    final pets = await repo.petsFor(HouseholdId('h1'));
    expect(pets, hasLength(1));
    expect(pets.first.id.value, 'pet1');
  });

  test('persists invite [REQ-INV-001]', () async {
    await repo.createHouseholdWithOwner(
      userId: UserId('u1'),
      email: EmailAddress('owner@muru.app'),
      householdId: HouseholdId('h1'),
      participantId: ParticipantId('p1'),
      passwordHash: PasswordHash('fixture\$test'),
    );
    await repo.saveInvite(
      Invite(
        id: InviteId('i1'),
        householdId: HouseholdId('h1'),
        code: InviteCode('JOIN1'),
      ),
    );
    final invite = await repo.findInviteByCode(InviteCode('JOIN1'));
    expect(invite?.id.value, 'i1');
  });

  test('caches plan catalog snapshot [REQ-PLAN-001][FC-C1]', () async {
    await repo.cachePlanCatalog([
      CachedPlanTier(tier: PlanTier.free, maxSeats: 2),
      CachedPlanTier(tier: PlanTier.family, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyAi, maxSeats: 4),
      CachedPlanTier(tier: PlanTier.familyPlus, maxSeats: 6),
    ]);
    final cached = await repo.cachedPlanCatalog();
    expect(cached, hasLength(4));
    expect(cached.first.maxSeats, 2);
  });
}
