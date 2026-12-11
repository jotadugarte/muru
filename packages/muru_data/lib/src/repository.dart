import 'package:drift/drift.dart';
import 'package:muru_domain/muru_domain.dart';

import 'database.dart' hide Invite;

class CachedPlanTier {
  CachedPlanTier({required this.tier, required this.maxSeats});
  final PlanTier tier;
  final int maxSeats;
}

class HouseholdRecord {
  HouseholdRecord({required this.householdId, required this.ownerUserId});
  final HouseholdId householdId;
  final UserId ownerUserId;
}

class UserRecord {
  UserRecord({required this.id, required this.email});
  final UserId id;
  final EmailAddress email;
}

class PetRecord {
  PetRecord({required this.id, required this.householdId, required this.species, required this.name});
  final PetId id;
  final HouseholdId householdId;
  final SpeciesCode species;
  final String name;
}

/// On-device Cimientos store. REQ-HOG-001 / REQ-PET-001 / REQ-PLAN-001
class CimientosRepository {
  CimientosRepository(this.db);
  final MuruDatabase db;

  Future<HouseholdRecord> createHouseholdWithOwner({
    required UserId userId,
    required EmailAddress email,
    required HouseholdId householdId,
    required ParticipantId participantId,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    final already = await householdForUser(userId);
    if (already != null) {
      throw AlreadyInHouseholdException();
    }
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: userId.value,
              email: email.value,
              writtenAt: now,
            ),
          );
      await db.into(db.households).insert(
            HouseholdsCompanion.insert(
              id: householdId.value,
              ownerUserId: userId.value,
              writtenAt: now,
            ),
          );
      await db.into(db.participantes).insert(
            ParticipantesCompanion.insert(
              id: participantId.value,
              householdId: householdId.value,
              userId: userId.value,
              role: MemberRole.owner.name,
              writtenAt: now,
            ),
          );
    });
    final record = HouseholdRecord(householdId: householdId, ownerUserId: userId);
    assert(record.ownerUserId == userId, 'post: owner set');
    return record;
  }

  Future<HouseholdRecord?> getHousehold(HouseholdId id) async {
    final row = await (db.select(db.households)..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return HouseholdRecord(
      householdId: HouseholdId(row.id),
      ownerUserId: UserId(row.ownerUserId),
    );
  }

  Future<UserRecord?> getUser(UserId id) async {
    final row = await (db.select(db.users)..where((t) => t.id.equals(id.value))).getSingleOrNull();
    if (row == null) return null;
    return UserRecord(id: UserId(row.id), email: EmailAddress(row.email));
  }

  Future<void> addPet({
    required PetId petId,
    required HouseholdId householdId,
    required SpeciesCode species,
    required String name,
  }) async {
    assert(name.isNotEmpty, 'pre: pet name');
    await db.into(db.pets).insert(
          PetsCompanion.insert(
            id: petId.value,
            householdId: householdId.value,
            species: species.value,
            name: name,
            writtenAt: DateTime.now().toUtc(),
          ),
        );
  }

  Future<List<PetRecord>> petsFor(HouseholdId householdId) async {
    final rows = await (db.select(db.pets)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return [
      for (final row in rows)
        PetRecord(
          id: PetId(row.id),
          householdId: HouseholdId(row.householdId),
          species: SpeciesCode(row.species),
          name: row.name,
        ),
    ];
  }

  Future<void> saveInvite(Invite invite) async {
    await db.into(db.inviteRows).insert(
          InviteRowsCompanion.insert(
            id: invite.id.value,
            householdId: invite.householdId.value,
            code: invite.code.value,
            writtenAt: DateTime.now().toUtc(),
          ),
        );
  }

  Future<Invite?> findInviteByCode(InviteCode code) async {
    final row = await (db.select(db.inviteRows)..where((t) => t.code.equals(code.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return Invite(
      id: InviteId(row.id),
      householdId: HouseholdId(row.householdId),
      code: InviteCode(row.code),
    );
  }

  Future<void> cachePlanCatalog(List<CachedPlanTier> tiers) async {
    assert(tiers.length <= 16, 'pre: tier bound');
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      await db.delete(db.planCatalogCache).go();
      for (final t in tiers) {
        await db.into(db.planCatalogCache).insert(
              PlanCatalogCacheCompanion.insert(
                tier: t.tier.name,
                maxSeats: t.maxSeats,
                cachedAt: now,
              ),
            );
      }
    });
  }

  Future<List<CachedPlanTier>> cachedPlanCatalog() async {
    final rows = await db.select(db.planCatalogCache).get();
    return [
      for (final row in rows)
        CachedPlanTier(
          tier: PlanTier.values.firstWhere((e) => e.name == row.tier),
          maxSeats: row.maxSeats,
        ),
    ];
  }

  Future<void> addMember({
    required ParticipantId participantId,
    required HouseholdId householdId,
    required UserId userId,
    required EmailAddress email,
    required MemberRole role,
  }) async {
    assert(role == MemberRole.member || role == MemberRole.owner, 'pre: role');
    final already = await householdForUser(userId);
    if (already != null) {
      throw AlreadyInHouseholdException();
    }
    final now = DateTime.now().toUtc();
    final existingUser = await getUser(userId);
    if (existingUser == null) {
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: userId.value,
              email: email.value,
              writtenAt: now,
            ),
          );
    }
    await db.into(db.participantes).insert(
          ParticipantesCompanion.insert(
            id: participantId.value,
            householdId: householdId.value,
            userId: userId.value,
            role: role.name,
            writtenAt: now,
          ),
        );
  }

  Future<HouseholdId?> householdForUser(UserId userId) async {
    final row = await (db.select(db.participantes)
          ..where((t) => t.userId.equals(userId.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return HouseholdId(row.householdId);
  }

  Future<int> memberCount(HouseholdId householdId) async {
    final rows = await (db.select(db.participantes)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return rows.length;
  }

  Future<MemberRole?> roleInHousehold(UserId userId, HouseholdId householdId) async {
    final row = await (db.select(db.participantes)
          ..where((t) =>
              t.userId.equals(userId.value) & t.householdId.equals(householdId.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return MemberRole.values.firstWhere((r) => r.name == row.role);
  }

  Future<int> maxSeatsFromCache({int fallback = 2}) async {
    final cached = await cachedPlanCatalog();
    if (cached.isEmpty) return fallback;
    // Prefer family-like mid tier if present; else max of cached
    var seats = cached.first.maxSeats;
    for (final t in cached) {
      if (t.maxSeats > seats) seats = t.maxSeats;
    }
    // For invite headroom use household's assigned plan when known; Cimientos uses max cached as ceiling for smoke
    final free = cached.where((t) => t.tier == PlanTier.free);
    if (free.isNotEmpty) return free.first.maxSeats;
    return seats;
  }

  Future<void> deleteInvite(InviteCode code) async {
    await (db.delete(db.inviteRows)..where((t) => t.code.equals(code.value))).go();
  }

  Future<void> upsertPet({
    required PetId petId,
    required HouseholdId householdId,
    required SpeciesCode species,
    required String name,
    required DateTime writtenAt,
  }) async {
    assert(name.isNotEmpty, 'pre: name');
    final existing = await (db.select(db.pets)..where((t) => t.id.equals(petId.value)))
        .getSingleOrNull();
    if (existing != null && writtenAt.isBefore(existing.writtenAt.toUtc())) {
      return; // LWW keep existing
    }
    await db.into(db.pets).insertOnConflictUpdate(
          PetsCompanion.insert(
            id: petId.value,
            householdId: householdId.value,
            species: species.value,
            name: name,
            writtenAt: writtenAt.toUtc(),
          ),
        );
  }

}
