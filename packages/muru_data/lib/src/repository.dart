import 'package:drift/drift.dart';
import 'package:muru_domain/muru_domain.dart';

import 'database.dart' hide Invite;

class CachedPlanTier {
  CachedPlanTier({
    required this.tier,
    required this.maxSeats,
    this.maxLocalDocumentBytes = 5 * 1024 * 1024,
  });
  final PlanTier tier;
  final int maxSeats;

  /// Plan local-doc byte ceiling (FC-C1 / REQ-DOC-001). Default is Free smoke.
  final int maxLocalDocumentBytes;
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

  Future<void> upsertPetProfile(PetProfile pet, {required DateTime writtenAt}) async {
    assert(pet.name.isNotEmpty, 'pre: name');
    final at = writtenAt.toUtc();
    final row = PetsCompanion.insert(
      id: pet.id.value,
      householdId: pet.householdId.value,
      species: pet.species.value,
      name: pet.name,
      physique: Value(pet.physique),
      ageLabel: Value(pet.ageLabel),
      personality: Value(pet.personality),
      likes: Value(pet.likes),
      fears: Value(pet.fears),
      treatsToysFood: Value(pet.treatsToysFood),
      careInstructions: Value(pet.careInstructions),
      medicalNotes: Value(pet.medicalNotes),
      photoPath: Value(pet.photo.path),
      archived: Value(pet.archived),
      writtenAt: at,
    );
    await db.into(db.pets).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<PetProfile?> getPetProfile(PetId id) async {
    final row =
        await (db.select(db.pets)..where((t) => t.id.equals(id.value))).getSingleOrNull();
    if (row == null) return null;
    return PetProfile(
      id: PetId(row.id),
      householdId: HouseholdId(row.householdId),
      species: SpeciesCode(row.species),
      name: row.name,
      physique: row.physique,
      ageLabel: row.ageLabel,
      personality: row.personality,
      likes: row.likes,
      fears: row.fears,
      treatsToysFood: row.treatsToysFood,
      careInstructions: row.careInstructions,
      medicalNotes: row.medicalNotes,
      photo: PhotoRef(row.photoPath),
      archived: row.archived,
    );
  }

  Future<void> setPetArchived(
    PetId id, {
    required bool archived,
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    await (db.update(db.pets)
          ..where(
            (t) => t.id.equals(id.value) & t.writtenAt.isSmallerOrEqualValue(at),
          ))
        .write(
      PetsCompanion(
        archived: Value(archived),
        writtenAt: Value(at),
      ),
    );
  }

  Future<void> saveFeedingSchedule(
    FeedingSchedule schedule, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = FeedingScheduleRowsCompanion.insert(
      id: schedule.id.value,
      petId: schedule.petId.value,
      label: schedule.label,
      portionValue: schedule.portion.value.toDouble(),
      portionUnit: schedule.portion.unit,
      writtenAt: at,
    );
    await db.into(db.feedingScheduleRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<FeedingSchedule>> feedingSchedulesFor(PetId petId) async {
    final rows = await (db.select(db.feedingScheduleRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        FeedingSchedule(
          id: FeedingScheduleId(row.id),
          petId: PetId(row.petId),
          label: row.label,
          portion: PortionAmount(value: row.portionValue, unit: row.portionUnit),
        ),
    ];
  }

  Future<void> saveFeedingLog(
    FeedingLog log, {
    String? id,
    DateTime? writtenAt,
  }) async {
    final entityId =
        id ?? '${log.scheduleId.value}-${log.at.toUtc().toIso8601String()}';
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = FeedingLogRowsCompanion.insert(
      id: entityId,
      scheduleId: log.scheduleId.value,
      petId: log.petId.value,
      outcome: log.outcome.name,
      completedBy: log.completedBy.value,
      note: Value(log.note),
      at: log.at.toUtc(),
      writtenAt: at,
    );
    await db.into(db.feedingLogRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<FeedingLog>> feedingLogsFor(FeedingScheduleId scheduleId) async {
    final rows = await (db.select(db.feedingLogRows)
          ..where((t) => t.scheduleId.equals(scheduleId.value)))
        .get();
    return [
      for (final row in rows)
        FeedingLog(
          scheduleId: FeedingScheduleId(row.scheduleId),
          petId: PetId(row.petId),
          outcome: FeedingOutcome.values.firstWhere((e) => e.name == row.outcome),
          completedBy: ParticipantId(row.completedBy),
          at: row.at.toUtc(),
          note: row.note,
        ),
    ];
  }

  Future<List<({String id, FeedingLog log, DateTime writtenAt})>> feedingLogsForPet(
    PetId petId,
  ) async {
    final rows = await (db.select(db.feedingLogRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          id: row.id,
          log: FeedingLog(
            scheduleId: FeedingScheduleId(row.scheduleId),
            petId: PetId(row.petId),
            outcome: FeedingOutcome.values.firstWhere((e) => e.name == row.outcome),
            completedBy: ParticipantId(row.completedBy),
            at: row.at.toUtc(),
            note: row.note,
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<DateTime?> petWrittenAt(PetId id) async {
    final row =
        await (db.select(db.pets)..where((t) => t.id.equals(id.value))).getSingleOrNull();
    return row?.writtenAt.toUtc();
  }

  Future<List<({FeedingSchedule schedule, DateTime writtenAt})>> feedingSchedulesWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.feedingScheduleRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          schedule: FeedingSchedule(
            id: FeedingScheduleId(row.id),
            petId: PetId(row.petId),
            label: row.label,
            portion: PortionAmount(value: row.portionValue, unit: row.portionUnit),
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<List<({ActiveMedication med, DateTime writtenAt})>> medicationsWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.medications)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          med: ActiveMedication(
            id: MedicationId(row.id),
            petId: PetId(row.petId),
            name: row.name,
            doseText: row.doseText,
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<List<({VaccineRecord vaccine, DateTime writtenAt})>> vaccinesWithWrittenAt(
    PetId petId,
  ) async {
    final rows =
        await (db.select(db.vaccines)..where((t) => t.petId.equals(petId.value))).get();
    return [
      for (final row in rows)
        (
          vaccine: VaccineRecord(
            id: VaccineRecordId(row.id),
            petId: PetId(row.petId),
            name: row.name,
            dueAt: row.dueAt.toUtc(),
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<List<({LocalDocument doc, DateTime writtenAt})>> documentsWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.localDocumentRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          doc: LocalDocument(
            id: DocumentId(row.id),
            petId: PetId(row.petId),
            mimeType: MimeType.values.firstWhere((e) => e.name == row.mimeType),
            path: FilePath(row.path),
            size: StorageBytes(row.sizeBytes),
            kind: LocalDocKind.values.firstWhere((e) => e.name == row.kind),
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<List<({CalendarEvent event, DateTime writtenAt})>> calendarEventsWithWrittenAt(
    HouseholdId householdId,
  ) async {
    final rows = await (db.select(db.calendarEventRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return [
      for (final row in rows)
        (
          event: CalendarEvent(
            id: CalendarEventId(row.id),
            householdId: HouseholdId(row.householdId),
            petId: row.petId == null ? null : PetId(row.petId!),
            kind: EventKind.values.firstWhere((e) => e.name == row.kind),
            title: row.title,
            startsAt: row.startsAt.toUtc(),
            status: CalendarEventStatus.values.firstWhere((e) => e.name == row.status),
            linkedMedicationId: row.linkedMedicationId == null
                ? null
                : MedicationId(row.linkedMedicationId!),
            externalGoogleId: row.externalGoogleId,
            externalAppleId: row.externalAppleId,
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<void> saveCalendarEvent(
    CalendarEvent event, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = CalendarEventRowsCompanion.insert(
      id: event.id.value,
      householdId: event.householdId.value,
      petId: Value(event.petId?.value),
      kind: event.kind.name,
      title: event.title,
      startsAt: event.startsAt.toUtc(),
      status: event.status.name,
      linkedMedicationId: Value(event.linkedMedicationId?.value),
      externalGoogleId: Value(event.externalGoogleId),
      externalAppleId: Value(event.externalAppleId),
      writtenAt: at,
    );
    await db.into(db.calendarEventRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<CalendarEvent>> calendarEventsForHousehold(HouseholdId householdId) async {
    final rows = await (db.select(db.calendarEventRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return [
      for (final row in rows)
        CalendarEvent(
          id: CalendarEventId(row.id),
          householdId: HouseholdId(row.householdId),
          petId: row.petId == null ? null : PetId(row.petId!),
          kind: EventKind.values.firstWhere((e) => e.name == row.kind),
          title: row.title,
          startsAt: row.startsAt.toUtc(),
          status: CalendarEventStatus.values.firstWhere((e) => e.name == row.status),
          linkedMedicationId: row.linkedMedicationId == null
              ? null
              : MedicationId(row.linkedMedicationId!),
          externalGoogleId: row.externalGoogleId,
          externalAppleId: row.externalAppleId,
        ),
    ];
  }

  Future<void> saveMedication(
    ActiveMedication med, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = MedicationsCompanion.insert(
      id: med.id.value,
      petId: med.petId.value,
      name: med.name,
      doseText: med.doseText,
      writtenAt: at,
    );
    await db.into(db.medications).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<ActiveMedication>> medicationsFor(PetId petId) async {
    final rows = await (db.select(db.medications)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        ActiveMedication(
          id: MedicationId(row.id),
          petId: PetId(row.petId),
          name: row.name,
          doseText: row.doseText,
        ),
    ];
  }

  Future<void> saveVaccine(
    VaccineRecord vaccine, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = VaccinesCompanion.insert(
      id: vaccine.id.value,
      petId: vaccine.petId.value,
      name: vaccine.name,
      dueAt: vaccine.dueAt.toUtc(),
      writtenAt: at,
    );
    await db.into(db.vaccines).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<VaccineRecord>> vaccinesFor(PetId petId) async {
    final rows =
        await (db.select(db.vaccines)..where((t) => t.petId.equals(petId.value))).get();
    return [
      for (final row in rows)
        VaccineRecord(
          id: VaccineRecordId(row.id),
          petId: PetId(row.petId),
          name: row.name,
          dueAt: row.dueAt.toUtc(),
        ),
    ];
  }

  Future<void> saveLocalDocumentMeta(
    LocalDocument doc, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = LocalDocumentRowsCompanion.insert(
      id: doc.id.value,
      petId: doc.petId.value,
      mimeType: doc.mimeType.name,
      path: doc.path.value,
      sizeBytes: doc.size.value,
      kind: doc.kind.name,
      writtenAt: at,
    );
    await db.into(db.localDocumentRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<LocalDocument>> documentsFor(PetId petId) async {
    final rows = await (db.select(db.localDocumentRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        LocalDocument(
          id: DocumentId(row.id),
          petId: PetId(row.petId),
          mimeType: MimeType.values.firstWhere((e) => e.name == row.mimeType),
          path: FilePath(row.path),
          size: StorageBytes(row.sizeBytes),
          kind: LocalDocKind.values.firstWhere((e) => e.name == row.kind),
        ),
    ];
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
                maxLocalDocumentBytes: Value(t.maxLocalDocumentBytes),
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
          maxLocalDocumentBytes: row.maxLocalDocumentBytes,
        ),
    ];
  }

  /// Local document byte limit from cached Free tier (FC-C1). REQ-DOC-001
  Future<int> localDocumentByteLimit({int fallback = 5 * 1024 * 1024}) async {
    final cached = await cachedPlanCatalog();
    final free = cached.where((t) => t.tier == PlanTier.free);
    if (free.isNotEmpty) return free.first.maxLocalDocumentBytes;
    if (cached.isNotEmpty) return cached.first.maxLocalDocumentBytes;
    return fallback;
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
    final at = writtenAt.toUtc();
    final row = PetsCompanion.insert(
      id: petId.value,
      householdId: householdId.value,
      species: species.value,
      name: name,
      writtenAt: at,
    );
    await db.into(db.pets).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  /// LWW upsert for arbitrary sync entity rows (Primer producto). REQ-SYNC-002
  Future<void> upsertSyncEntity({
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
    required DateTime writtenAt,
  }) async {
    assert(entityType.isNotEmpty && entityId.isNotEmpty, 'pre: entity keys');
    switch (entityType) {
      case 'pet':
        await _upsertSyncedPet(entityId, payload, writtenAt);
      case 'feeding_schedule':
        await _upsertSyncedFeedingSchedule(entityId, payload, writtenAt);
      case 'feeding_log':
        await _upsertSyncedFeedingLog(entityId, payload, writtenAt);
      case 'calendar_event':
        await _upsertSyncedCalendarEvent(entityId, payload, writtenAt);
      case 'medication':
        await _upsertSyncedMedication(entityId, payload, writtenAt);
      case 'vaccine':
        await _upsertSyncedVaccine(entityId, payload, writtenAt);
      case 'local_document_meta':
        await _upsertSyncedDocumentMeta(entityId, payload, writtenAt);
      case 'pet_skeleton':
        await upsertPet(
          petId: PetId(entityId),
          householdId: HouseholdId(payload['householdId']! as String),
          species: SpeciesCode(payload['species']! as String),
          name: payload['name']! as String,
          writtenAt: writtenAt,
        );
      default:
        break;
    }
  }

  Future<void> _upsertSyncedPet(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await upsertPetProfile(
      PetProfile(
        id: PetId(entityId),
        householdId: HouseholdId(payload['householdId']! as String),
        species: SpeciesCode(payload['species']! as String),
        name: payload['name']! as String,
        physique: (payload['physique'] as String?) ?? '',
        ageLabel: (payload['ageLabel'] as String?) ?? '',
        personality: (payload['personality'] as String?) ?? '',
        likes: (payload['likes'] as String?) ?? '',
        fears: (payload['fears'] as String?) ?? '',
        treatsToysFood: (payload['treatsToysFood'] as String?) ?? '',
        careInstructions: (payload['careInstructions'] as String?) ?? '',
        medicalNotes: (payload['medicalNotes'] as String?) ?? '',
        photo: PhotoRef((payload['photoPath'] as String?) ?? ''),
        archived: (payload['archived'] as bool?) ?? false,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedFeedingSchedule(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveFeedingSchedule(
      FeedingSchedule(
        id: FeedingScheduleId(entityId),
        petId: PetId(payload['petId']! as String),
        label: payload['label']! as String,
        portion: PortionAmount(
          value: (payload['portionValue'] as num).toDouble(),
          unit: payload['portionUnit']! as String,
        ),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedFeedingLog(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveFeedingLog(
      FeedingLog(
        scheduleId: FeedingScheduleId(payload['scheduleId']! as String),
        petId: PetId(payload['petId']! as String),
        outcome: FeedingOutcome.values.firstWhere((e) => e.name == payload['outcome']),
        completedBy: ParticipantId(payload['completedBy']! as String),
        at: DateTime.parse(payload['at']! as String),
        note: payload['note'] as String?,
      ),
      id: entityId,
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedCalendarEvent(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveCalendarEvent(
      CalendarEvent(
        id: CalendarEventId(entityId),
        householdId: HouseholdId(payload['householdId']! as String),
        petId: payload['petId'] == null ? null : PetId(payload['petId']! as String),
        kind: EventKind.values.firstWhere((e) => e.name == payload['kind']),
        title: payload['title']! as String,
        startsAt: DateTime.parse(payload['startsAt']! as String),
        status: CalendarEventStatus.values.firstWhere((e) => e.name == payload['status']),
        linkedMedicationId: payload['linkedMedicationId'] == null
            ? null
            : MedicationId(payload['linkedMedicationId']! as String),
        externalGoogleId: payload['externalGoogleId'] as String?,
        externalAppleId: payload['externalAppleId'] as String?,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedMedication(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveMedication(
      ActiveMedication(
        id: MedicationId(entityId),
        petId: PetId(payload['petId']! as String),
        name: payload['name']! as String,
        doseText: payload['doseText']! as String,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedVaccine(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveVaccine(
      VaccineRecord(
        id: VaccineRecordId(entityId),
        petId: PetId(payload['petId']! as String),
        name: payload['name']! as String,
        dueAt: DateTime.parse(payload['dueAt']! as String),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedDocumentMeta(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId(entityId),
        petId: PetId(payload['petId']! as String),
        mimeType: MimeType.values.firstWhere((e) => e.name == payload['mimeType']),
        path: FilePath(payload['path']! as String),
        size: StorageBytes(payload['sizeBytes']! as int),
        kind: LocalDocKind.values.firstWhere((e) => e.name == payload['kind']),
      ),
      writtenAt: writtenAt,
    );
  }
}
