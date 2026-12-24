import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:muru_domain/muru_domain.dart';

import 'database.dart' hide Invite;

class DocumentMetaDelete {
  DocumentMetaDelete({required this.id, required this.writtenAt});
  final DocumentId id;
  final DateTime writtenAt;
}

class CachedPlanTier {
  CachedPlanTier({
    required this.tier,
    required this.maxSeats,
    this.maxLocalDocumentBytes = 5 * 1024 * 1024,
    this.maxPets = 2,
    this.maxFileSizeBytes = 10 * 1024 * 1024,
    this.uploadPaceFiles = 20,
    this.uploadPaceWindowMinutes = 10,
    Map<String, bool>? features,
  }) : features = Map<String, bool>.unmodifiable(features ?? const {});
  final PlanTier tier;
  final int maxSeats;

  /// Plan local-doc byte ceiling (FC-C1 / REQ-DOC-001). Default is Free smoke.
  final int maxLocalDocumentBytes;

  /// Remote active-pet quota (REQ-PLAN-002 / RISK-MAXPETS).
  final int maxPets;

  /// Per-file household upload cap. REQ-DOC-007
  final int maxFileSizeBytes;
  final int uploadPaceFiles;
  final int uploadPaceWindowMinutes;

  /// Closed feature map from catalog (REQ-PLAN-003).
  final Map<String, bool> features;

  PlanFeatureEntitlements entitlements() =>
      PlanFeatureEntitlements(features: features);
}

class HouseholdRecord {
  HouseholdRecord({required this.householdId, required this.ownerUserId});
  final HouseholdId householdId;
  final UserId ownerUserId;
}

class UserRecord {
  UserRecord({required this.id, required this.email, this.passwordHash});
  final UserId id;
  final EmailAddress email;
  final PasswordHash? passwordHash;
}

class PasswordResetRecord {
  PasswordResetRecord({required this.userId, required this.expiresAt});
  final UserId userId;
  final DateTime expiresAt;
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
  PlanTier assignedHouseholdPlan = PlanTier.free;

  void assignHouseholdPlan(PlanTier tier) {
    assignedHouseholdPlan = tier;
  }

  Future<HouseholdRecord> createHouseholdWithOwner({
    required UserId userId,
    required EmailAddress email,
    required HouseholdId householdId,
    required ParticipantId participantId,
    required PasswordHash passwordHash,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    assert(passwordHash.value.isNotEmpty, 'pre: passwordHash REQ-AUTH-002');
    final already = await householdForUser(userId);
    if (already != null) {
      throw AlreadyInHouseholdException();
    }
    final emailTaken = await findUserByEmail(email);
    if (emailTaken != null && emailTaken.id != userId) {
      throw StateError('email already registered');
    }
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      final existingUser = await getUser(userId);
      if (existingUser == null) {
        await db.into(db.users).insert(
              UsersCompanion.insert(
                id: userId.value,
                email: email.normalized,
                passwordHash: Value(passwordHash.value),
                writtenAt: now,
              ),
            );
      } else {
        await (db.update(db.users)..where((t) => t.id.equals(userId.value))).write(
              UsersCompanion(
                email: Value(email.normalized),
                passwordHash: Value(passwordHash.value),
                writtenAt: Value(now),
              ),
            );
      }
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

  /// Insert household row without claiming the caller as Dueño. REQ-INV-001
  Future<void> ensureHouseholdShell({
    required HouseholdId householdId,
    required UserId ownerUserId,
  }) async {
    assert(householdId.value.isNotEmpty, 'pre: householdId');
    assert(ownerUserId.value.isNotEmpty, 'pre: ownerUserId');
    final existing = await getHousehold(householdId);
    if (existing == null) {
      await db.into(db.households).insert(
            HouseholdsCompanion.insert(
              id: householdId.value,
              ownerUserId: ownerUserId.value,
              writtenAt: DateTime.now().toUtc(),
            ),
          );
    }
    assert((await getHousehold(householdId)) != null, 'post: household shell');
  }

  Future<UserRecord?> getUser(UserId id) async {
    final row = await (db.select(db.users)..where((t) => t.id.equals(id.value))).getSingleOrNull();
    if (row == null) return null;
    return _userFromRow(row);
  }

  UserRecord _userFromRow(User row) {
    PasswordHash? hash;
    if (row.passwordHash.isNotEmpty) {
      hash = PasswordHash(row.passwordHash);
    }
    return UserRecord(
      id: UserId(row.id),
      email: EmailAddress(row.email),
      passwordHash: hash,
    );
  }

  Future<UserRecord?> findUserByEmail(EmailAddress email) async {
    final row = await (db.select(db.users)
          ..where((t) => t.email.equals(email.normalized)))
        .getSingleOrNull();
    if (row == null) return null;
    return _userFromRow(row);
  }

  /// Upsert user email + password hash. REQ-AUTH-002
  Future<void> setUserPassword({
    required UserId userId,
    required EmailAddress email,
    required PasswordHash passwordHash,
  }) async {
    assert(passwordHash.value.isNotEmpty, 'pre: passwordHash');
    final now = DateTime.now().toUtc();
    final byEmail = await findUserByEmail(email);
    if (byEmail != null && byEmail.id != userId) {
      throw StateError('email already registered');
    }
    final existing = await getUser(userId);
    if (existing == null) {
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: userId.value,
              email: email.normalized,
              passwordHash: Value(passwordHash.value),
              writtenAt: now,
            ),
          );
    } else {
      await (db.update(db.users)..where((t) => t.id.equals(userId.value))).write(
            UsersCompanion(
              email: Value(email.normalized),
              passwordHash: Value(passwordHash.value),
              writtenAt: Value(now),
            ),
          );
    }
    assert(
      (await getUser(userId))?.passwordHash == passwordHash,
      'post: passwordHash stored',
    );
  }

  Future<void> updateUserPasswordHash({
    required UserId userId,
    required PasswordHash passwordHash,
  }) async {
    assert(userId.value.isNotEmpty, 'pre: userId');
    assert(passwordHash.value.isNotEmpty, 'pre: passwordHash');
    await (db.update(db.users)..where((t) => t.id.equals(userId.value))).write(
          UsersCompanion(
            passwordHash: Value(passwordHash.value),
            writtenAt: Value(DateTime.now().toUtc()),
          ),
        );
    assert(
      (await getUser(userId))?.passwordHash == passwordHash,
      'post: passwordHash updated',
    );
  }

  Future<void> savePasswordResetToken({
    required PasswordResetToken token,
    required UserId userId,
    required DateTime expiresAt,
  }) async {
    assert(token.value.isNotEmpty, 'pre: reset token');
    assert(userId.value.isNotEmpty, 'pre: userId');
    final now = DateTime.now().toUtc();
    await db.into(db.passwordResetRows).insertOnConflictUpdate(
          PasswordResetRowsCompanion.insert(
            token: token.value,
            userId: userId.value,
            expiresAt: expiresAt.toUtc(),
            writtenAt: now,
          ),
        );
    final saved = await (db.select(db.passwordResetRows)
          ..where((t) => t.token.equals(token.value)))
        .getSingleOrNull();
    assert(saved != null, 'post: reset token saved');
  }

  /// Returns record and deletes token when valid; null if missing/expired. REQ-AUTH-003
  Future<PasswordResetRecord?> consumePasswordResetToken(
    PasswordResetToken token,
  ) async {
    assert(token.value.isNotEmpty, 'pre: reset token');
    final row = await (db.select(db.passwordResetRows)
          ..where((t) => t.token.equals(token.value)))
        .getSingleOrNull();
    if (row == null) return null;
    await (db.delete(db.passwordResetRows)
          ..where((t) => t.token.equals(token.value)))
        .go();
    final gone = await (db.select(db.passwordResetRows)
          ..where((t) => t.token.equals(token.value)))
        .getSingleOrNull();
    assert(gone == null, 'post: reset token consumed');
    if (row.expiresAt.isBefore(DateTime.now().toUtc())) return null;
    return PasswordResetRecord(
      userId: UserId(row.userId),
      expiresAt: row.expiresAt,
    );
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
      preferredWeightUnit: Value(pet.preferredWeightUnit.name),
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
      preferredWeightUnit: WeightUnit.values.firstWhere(
        (e) => e.name == row.preferredWeightUnit,
        orElse: () => WeightUnit.kg,
      ),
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
          med: _medFromRow(row),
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
          vaccine: _vaccineFromRow(row),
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
    final out = <({LocalDocument doc, DateTime writtenAt})>[];
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add((doc: _documentFromRow(row), writtenAt: row.writtenAt.toUtc()));
    }
    return out;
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
            linkedTreatmentPlanId: row.linkedTreatmentPlanId == null
                ? null
                : TreatmentPlanId(row.linkedTreatmentPlanId!),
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
      linkedTreatmentPlanId: Value(event.linkedTreatmentPlanId?.value),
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
    final stored = await (db.select(db.calendarEventRows)
          ..where((t) => t.id.equals(event.id.value)))
        .getSingleOrNull();
    // LWW win stores `at`; a rejected older write leaves a newer `writtenAt`.
    final applied = stored != null && !stored.writtenAt.isAfter(at);
    final planId = event.linkedTreatmentPlanId;
    if (applied && planId != null) {
      await _mergeEventLinkOntoPlan(planId: planId, eventId: event.id);
    }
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
          linkedTreatmentPlanId: row.linkedTreatmentPlanId == null
              ? null
              : TreatmentPlanId(row.linkedTreatmentPlanId!),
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
      status: Value(med.status.name),
      startedAt: Value(med.startedAt?.toUtc()),
      endedAt: Value(med.endedAt?.toUtc()),
      note: Value(med.note),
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
        _medFromRow(row),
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
      status: Value(vaccine.status.name),
      appliedAt: Value(vaccine.appliedAt?.toUtc()),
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
        _vaccineFromRow(row),
    ];
  }

  Future<void> saveLocalDocumentMeta(
    LocalDocument doc, {
    DateTime? writtenAt,
  }) async {
    assert(doc.id.value.isNotEmpty, 'pre: id');
    assert(doc.petId.value.isNotEmpty, 'pre: petId');
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final tomb = await (db.select(db.documentMetaDeleteRows)
          ..where((t) => t.id.equals(doc.id.value)))
        .getSingleOrNull();
    if (tomb != null && !tomb.writtenAt.toUtc().isBefore(at)) return;
    final row = LocalDocumentRowsCompanion.insert(
      id: doc.id.value,
      petId: doc.petId.value,
      mimeType: doc.mimeType.name,
      path: _persistDocumentPath(doc.path.value),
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
    final stored = await (db.select(db.localDocumentRows)
          ..where((t) => t.id.equals(doc.id.value)))
        .getSingleOrNull();
    assert(stored != null, 'post: meta stored');
  }

  /// REQ-DOC-005 / OS-7 — confirmed delete removes metadata household-wide
  Future<void> deleteLocalDocumentMeta(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final at = DateTime.now().toUtc();
    await db.into(db.documentMetaDeleteRows).insert(
          DocumentMetaDeleteRowsCompanion.insert(id: id.value, writtenAt: at),
          onConflict: DoUpdate(
            (_) => DocumentMetaDeleteRowsCompanion.insert(
              id: id.value,
              writtenAt: at,
            ),
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    await (db.delete(db.localDocumentRows)..where((t) => t.id.equals(id.value)))
        .go();
    await markLabAttachmentsMissing(id);
    assert(
      (await (db.select(db.localDocumentRows)
                ..where((t) => t.id.equals(id.value)))
              .get())
          .isEmpty,
      'post: meta deleted',
    );
  }

  Future<List<DocumentMetaDelete>> documentMetaDeletes() async {
    final rows = await db.select(db.documentMetaDeleteRows).get();
    final out = <DocumentMetaDelete>[];
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(
        DocumentMetaDelete(
          id: DocumentId(row.id),
          writtenAt: row.writtenAt.toUtc(),
        ),
      );
    }
    return out;
  }

  Future<void> applyDocumentMetaDelete(DocumentId id, DateTime writtenAt) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final at = writtenAt.toUtc();
    await db.into(db.documentMetaDeleteRows).insert(
          DocumentMetaDeleteRowsCompanion.insert(id: id.value, writtenAt: at),
          onConflict: DoUpdate(
            (_) => DocumentMetaDeleteRowsCompanion.insert(
              id: id.value,
              writtenAt: at,
            ),
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    final existing = await (db.select(db.localDocumentRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    if (existing != null && existing.writtenAt.toUtc().isAfter(at)) return;
    await (db.delete(db.localDocumentRows)..where((t) => t.id.equals(id.value)))
        .go();
    await markLabAttachmentsMissing(id);
    assert(
      (await (db.select(db.localDocumentRows)
                ..where((t) => t.id.equals(id.value)))
              .get())
          .isEmpty,
      'post: meta deleted',
    );
  }

  Future<bool> _documentTombstoned(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final row = await (db.select(db.documentMetaDeleteRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    return row != null;
  }

  /// Persist a missing lab attachment with a newer LWW clock. REQ-SAL-005
  Future<void> markLabAttachmentsMissing(DocumentId id) async {
    assert(id.value.isNotEmpty, 'pre: id');
    final rows = await (db.select(db.labResultRows)
          ..where((t) => t.attachmentId.equals(id.value)))
        .get();
    const max = 5000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      await _writeLabAttachmentMissing(row);
    }
    assert(n <= max, 'post: labs marked');
  }

  Future<void> _writeLabAttachmentMissing(LabResultRow row) async {
    final next = _laterWrittenAt(row.writtenAt.toUtc());
    await (db.update(db.labResultRows)..where((t) => t.id.equals(row.id))).write(
      LabResultRowsCompanion(
        attachmentId: const Value(null),
        attachmentMissing: const Value(true),
        writtenAt: Value(next),
      ),
    );
  }

  DateTime _laterWrittenAt(DateTime previous) {
    final now = DateTime.now().toUtc();
    final prior = previous.toUtc();
    // Drift stores writtenAt as unix seconds; a same-second bump must still win.
    if (now.difference(prior).inSeconds >= 1) return now;
    return prior.add(const Duration(seconds: 1));
  }

  Future<List<LocalDocument>> documentsFor(PetId petId) async {
    final rows = await (db.select(db.localDocumentRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    final out = <LocalDocument>[];
    const max = 100000;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(_documentFromRow(row));
    }
    return out;
  }

  LocalDocument _documentFromRow(LocalDocumentRow row) {
    return LocalDocument(
      id: DocumentId(row.id),
      petId: PetId(row.petId),
      mimeType: MimeType.values.firstWhere((e) => e.name == row.mimeType),
      path: _localDocumentPath(row.id, row.path),
      size: StorageBytes(row.sizeBytes),
      kind: LocalDocKind.values.firstWhere((e) => e.name == row.kind),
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
    const max = 16;
    final count = tiers.length > max ? max : tiers.length;
    assert(count <= max, 'pre: tier bound');
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      await db.delete(db.planCatalogCache).go();
      var n = 0;
      for (final t in tiers) {
        if (n >= max) break;
        assert(n < max, 'pre: bounded');
        n++;
        await db.into(db.planCatalogCache).insert(
              PlanCatalogCacheCompanion.insert(
                tier: t.tier.name,
                maxSeats: t.maxSeats,
                maxLocalDocumentBytes: Value(t.maxLocalDocumentBytes),
                maxPets: Value(t.maxPets),
                featuresJson: Value(jsonEncode(t.features)),
                maxFileSizeBytes: Value(t.maxFileSizeBytes),
                uploadPaceFiles: Value(t.uploadPaceFiles),
                uploadPaceWindowMinutes: Value(t.uploadPaceWindowMinutes),
                cachedAt: now,
              ),
            );
      }
    });
    assert((await cachedPlanCatalog()).length == count, 'post: catalog cached');
  }

  Future<List<CachedPlanTier>> cachedPlanCatalog() async {
    final rows = await db.select(db.planCatalogCache).get();
    final out = <CachedPlanTier>[];
    const max = 16;
    var n = 0;
    for (final row in rows) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      out.add(
        CachedPlanTier(
          tier: PlanTier.values.firstWhere((e) => e.name == row.tier),
          maxSeats: row.maxSeats,
          maxLocalDocumentBytes: row.maxLocalDocumentBytes,
          maxPets: row.maxPets,
          maxFileSizeBytes: row.maxFileSizeBytes,
          uploadPaceFiles: row.uploadPaceFiles,
          uploadPaceWindowMinutes: row.uploadPaceWindowMinutes,
          features: _decodeFeatures(row.featuresJson),
        ),
      );
    }
    return out;
  }

  Map<String, bool> _decodeFeatures(String raw) {
    if (raw.trim().isEmpty) return const {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const {};
    return {
      for (final e in decoded.entries) '${e.key}': e.value == true,
    };
  }

  /// Household per-file max from cached catalog. REQ-DOC-007
  Future<int> localDocumentByteLimit({int fallback = 10 * 1024 * 1024}) async {
    final cached = await cachedPlanCatalog();
    final match = cached.where((t) => t.tier == assignedHouseholdPlan);
    if (match.isNotEmpty) return match.first.maxFileSizeBytes;
    final free = cached.where((t) => t.tier == PlanTier.free);
    if (free.isNotEmpty) return free.first.maxFileSizeBytes;
    if (cached.isNotEmpty) return cached.first.maxFileSizeBytes;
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
    final emailTaken = await findUserByEmail(email);
    if (emailTaken != null && emailTaken.id != userId) {
      throw StateError('email already registered');
    }
    final now = DateTime.now().toUtc();
    final existingUser = await getUser(userId);
    if (existingUser == null) {
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: userId.value,
              email: email.normalized,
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

  /// Active-pet quota from cached Free tier (RISK-MAXPETS / REQ-PLAN-002).
  Future<int> maxPetsFromCache({
    PlanTier tier = PlanTier.free,
    int fallback = 2,
  }) async {
    final cached = await cachedPlanCatalog();
    final match = cached.where((t) => t.tier == tier);
    if (match.isNotEmpty) return match.first.maxPets;
    if (cached.isNotEmpty) return cached.first.maxPets;
    return fallback;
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
      case 'weight_entry':
        await _upsertSyncedWeightEntry(entityId, payload, writtenAt);
      case 'clinical_note':
        await _upsertSyncedClinicalNote(entityId, payload, writtenAt);
      case 'lab_result':
        await _upsertSyncedLabResult(entityId, payload, writtenAt);
      case 'treatment_plan':
        await _upsertSyncedTreatmentPlan(entityId, payload, writtenAt);
      case 'incident':
        await _upsertSyncedIncident(entityId, payload, writtenAt);
      case 'care_task':
        await _upsertSyncedCareTask(entityId, payload, writtenAt);
      case 'care_task_completion':
        await _upsertSyncedCareTaskCompletion(entityId, payload, writtenAt);
      case 'household_currency':
        await _upsertSyncedHouseholdCurrency(entityId, payload, writtenAt);
      case 'expense':
        await _upsertSyncedExpense(entityId, payload, writtenAt);
      case 'service_contact':
        await _upsertSyncedServiceContact(entityId, payload, writtenAt);
      case 'service_appointment':
        await _upsertSyncedServiceAppointment(entityId, payload, writtenAt);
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
        preferredWeightUnit: WeightUnit.values.firstWhere(
          (e) => e.name == (payload['preferredWeightUnit'] as String? ?? 'kg'),
          orElse: () => WeightUnit.kg,
        ),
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
        linkedTreatmentPlanId: payload['linkedTreatmentPlanId'] == null
            ? null
            : TreatmentPlanId(payload['linkedTreatmentPlanId']! as String),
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
        status: MedicationStatus.values.firstWhere(
          (e) => e.name == (payload['status'] as String? ?? 'active'),
          orElse: () => MedicationStatus.active,
        ),
        startedAt: payload['startedAt'] == null
            ? null
            : DateTime.parse(payload['startedAt']! as String),
        endedAt: payload['endedAt'] == null
            ? null
            : DateTime.parse(payload['endedAt']! as String),
        note: payload['note'] as String?,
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
        status: VaccineStatus.values.firstWhere(
          (e) => e.name == (payload['status'] as String? ?? 'scheduled'),
          orElse: () => VaccineStatus.scheduled,
        ),
        appliedAt: payload['appliedAt'] == null
            ? null
            : DateTime.parse(payload['appliedAt']! as String),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedDocumentMeta(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    if (payload['deleted'] == true) {
      await applyDocumentMetaDelete(DocumentId(entityId), writtenAt);
      return;
    }
    await saveLocalDocumentMeta(
      LocalDocument(
        id: DocumentId(entityId),
        petId: PetId(payload['petId']! as String),
        mimeType: MimeType.values.firstWhere((e) => e.name == payload['mimeType']),
        path: _syncedDocumentPath(entityId, payload['path']),
        size: StorageBytes(payload['sizeBytes']! as int),
        kind: LocalDocKind.values.firstWhere((e) => e.name == payload['kind']),
      ),
      writtenAt: writtenAt,
    );
  }

  ActiveMedication _medFromRow(Medication row) {
    return ActiveMedication(
      id: MedicationId(row.id),
      petId: PetId(row.petId),
      name: row.name,
      doseText: row.doseText,
      status: MedicationStatus.values.firstWhere(
        (e) => e.name == row.status,
        orElse: () => MedicationStatus.active,
      ),
      startedAt: row.startedAt?.toUtc(),
      endedAt: row.endedAt?.toUtc(),
      note: row.note,
    );
  }

  VaccineRecord _vaccineFromRow(Vaccine row) {
    return VaccineRecord(
      id: VaccineRecordId(row.id),
      petId: PetId(row.petId),
      name: row.name,
      dueAt: row.dueAt.toUtc(),
      status: VaccineStatus.values.firstWhere(
        (e) => e.name == row.status,
        orElse: () => VaccineStatus.scheduled,
      ),
      appliedAt: row.appliedAt?.toUtc(),
    );
  }

  Future<void> saveWeightEntry(WeightEntry entry, {DateTime? writtenAt}) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = WeightEntryRowsCompanion.insert(
      id: entry.id.value,
      petId: entry.petId.value,
      value: entry.amount.value,
      unit: entry.amount.unit.name,
      recordedAt: entry.recordedAt.toUtc(),
      writtenAt: at,
    );
    await db.into(db.weightEntryRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<WeightEntry>> weightEntriesFor(PetId petId) async {
    final rows = await (db.select(db.weightEntryRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        WeightEntry(
          id: WeightEntryId(row.id),
          petId: PetId(row.petId),
          amount: WeightAmount(
            value: row.value,
            unit: WeightUnit.values.firstWhere((e) => e.name == row.unit),
          ),
          recordedAt: row.recordedAt.toUtc(),
        ),
    ];
  }

  Future<List<({WeightEntry entry, DateTime writtenAt})>> weightEntriesWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.weightEntryRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          entry: WeightEntry(
            id: WeightEntryId(row.id),
            petId: PetId(row.petId),
            amount: WeightAmount(
              value: row.value,
              unit: WeightUnit.values.firstWhere((e) => e.name == row.unit),
            ),
            recordedAt: row.recordedAt.toUtc(),
          ),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  Future<void> saveClinicalNote(ClinicalNote note, {DateTime? writtenAt}) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final row = ClinicalNoteRowsCompanion.insert(
      id: note.id.value,
      petId: note.petId.value,
      authorId: note.author.value,
      label: note.label.wire,
      title: Value(note.title),
      body: note.body,
      recordedAt: note.recordedAt.toUtc(),
      linkedEventId: Value(note.linkedEventId?.value),
      linkedLabResultId: Value(note.linkedLabResultId?.value),
      writtenAt: at,
    );
    await db.into(db.clinicalNoteRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  Future<List<ClinicalNote>> clinicalNotesFor(PetId petId) async {
    final rows = await (db.select(db.clinicalNoteRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [for (final row in rows) _clinicalFromRow(row)];
  }

  Future<List<({ClinicalNote note, DateTime writtenAt})>> clinicalNotesWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.clinicalNoteRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (note: _clinicalFromRow(row), writtenAt: row.writtenAt.toUtc()),
    ];
  }

  ClinicalNote _clinicalFromRow(ClinicalNoteRow row) {
    return ClinicalNote(
      id: ClinicalNoteId(row.id),
      petId: PetId(row.petId),
      author: ParticipantId(row.authorId),
      label: ClinicalNoteLabel.fromWire(row.label),
      title: row.title,
      body: row.body,
      recordedAt: row.recordedAt.toUtc(),
      linkedEventId:
          row.linkedEventId == null ? null : CalendarEventId(row.linkedEventId!),
      linkedLabResultId: row.linkedLabResultId == null
          ? null
          : LabResultId(row.linkedLabResultId!),
    );
  }

  Future<void> saveLabResult(LabResult lab, {DateTime? writtenAt}) async {
    assert(lab.id.value.isNotEmpty, 'pre: lab id');
    assert(lab.petId.value.isNotEmpty, 'pre: petId');
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final analytes = <Map<String, Object?>>[];
    const max = 500;
    var n = 0;
    for (final a in lab.analytes) {
      if (n >= max) break;
      assert(n < max, 'pre: bounded');
      n++;
      analytes.add({
        'name': a.name,
        'valueText': a.valueText,
        'unitText': a.unitText,
        'note': a.note,
      });
    }
    final row = LabResultRowsCompanion.insert(
      id: lab.id.value,
      petId: lab.petId.value,
      title: lab.title,
      recordedAt: lab.recordedAt.toUtc(),
      clinic: Value(lab.clinic),
      analytesJson: jsonEncode(analytes),
      attachmentId: Value(lab.attachmentId?.value),
      attachmentMissing: Value(lab.attachmentMissing),
      writtenAt: at,
    );
    await db.into(db.labResultRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    final stored = await (db.select(db.labResultRows)
          ..where((t) => t.id.equals(lab.id.value)))
        .getSingleOrNull();
    assert(stored != null, 'post: lab stored');
  }

  Future<List<LabResult>> labResultsFor(PetId petId) async {
    final rows = await (db.select(db.labResultRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [for (final row in rows) _labFromRow(row)];
  }

  Future<List<({LabResult lab, DateTime writtenAt})>> labResultsWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.labResultRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (lab: _labFromRow(row), writtenAt: row.writtenAt.toUtc()),
    ];
  }

  LabResult _labFromRow(LabResultRow row) {
    final raw = jsonDecode(row.analytesJson) as List<dynamic>;
    final analytes = <LabAnalyte>[];
    for (var i = 0; i < raw.length && i < 500; i++) {
      final m = Map<String, Object?>.from(raw[i] as Map);
      analytes.add(
        LabAnalyte(
          name: m['name']! as String,
          valueText: m['valueText']! as String,
          unitText: m['unitText']! as String,
          note: m['note'] as String?,
        ),
      );
    }
    return LabResult(
      id: LabResultId(row.id),
      petId: PetId(row.petId),
      title: row.title,
      recordedAt: row.recordedAt.toUtc(),
      clinic: row.clinic,
      analytes: analytes,
      attachmentId:
          row.attachmentId == null ? null : DocumentId(row.attachmentId!),
      attachmentMissing: row.attachmentMissing,
    );
  }

  Future<void> saveTreatmentPlan(
    TreatmentPlanRecord plan, {
    Set<CalendarEventId>? linkedEventIds,
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    final existing = await (db.select(db.treatmentPlanRows)
          ..where((t) => t.id.equals(plan.id.value)))
        .getSingleOrNull();
    final linked = <CalendarEventId>{
      if (linkedEventIds != null)
        ...linkedEventIds
      else
        ..._linkedEventsFromJson(existing?.linkedEventIdsJson ?? '[]'),
      ...await _calendarEventIdsForPlan(plan.id),
    };
    final linksJson = jsonEncode([for (final e in linked) e.value]);
    final row = TreatmentPlanRowsCompanion.insert(
      id: plan.id.value,
      petId: plan.petId.value,
      name: plan.name,
      instructions: plan.instructions,
      startsAt: plan.startsAt.toUtc(),
      endsAt: Value(plan.endsAt?.toUtc()),
      status: plan.status.name,
      linkedEventIdsJson: Value(linksJson),
      writtenAt: at,
    );
    await db.into(db.treatmentPlanRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
  }

  /// Links-only update; keeps the plan's existing LWW `writtenAt` (REQ-SAL-006).
  Future<void> _mergeEventLinkOntoPlan({
    required TreatmentPlanId planId,
    required CalendarEventId eventId,
  }) async {
    final existing = await (db.select(db.treatmentPlanRows)
          ..where((t) => t.id.equals(planId.value)))
        .getSingleOrNull();
    if (existing == null) return;
    final linked = _linkedEventsFromJson(existing.linkedEventIdsJson);
    if (linked.contains(eventId)) return;
    linked.add(eventId);
    await (db.update(db.treatmentPlanRows)
          ..where((t) => t.id.equals(planId.value)))
        .write(
      TreatmentPlanRowsCompanion(
        linkedEventIdsJson: Value(
          jsonEncode([for (final e in linked) e.value]),
        ),
      ),
    );
  }

  Future<Set<CalendarEventId>> _calendarEventIdsForPlan(
    TreatmentPlanId planId,
  ) async {
    final rows = await (db.select(db.calendarEventRows)
          ..where((t) => t.linkedTreatmentPlanId.equals(planId.value)))
        .get();
    return {for (final row in rows) CalendarEventId(row.id)};
  }

  Future<List<TreatmentPlanRecord>> treatmentPlansFor(PetId petId) async {
    final rows = await (db.select(db.treatmentPlanRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [for (final row in rows) _planFromRow(row)];
  }

  Future<List<({TreatmentPlanRecord plan, Set<CalendarEventId> linked, DateTime writtenAt})>>
      treatmentPlansWithWrittenAt(PetId petId) async {
    final rows = await (db.select(db.treatmentPlanRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (
          plan: _planFromRow(row),
          linked: _linkedEventsFromJson(row.linkedEventIdsJson),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  TreatmentPlanRecord _planFromRow(TreatmentPlanRow row) {
    return TreatmentPlanRecord(
      id: TreatmentPlanId(row.id),
      petId: PetId(row.petId),
      name: row.name,
      instructions: row.instructions,
      startsAt: row.startsAt.toUtc(),
      endsAt: row.endsAt?.toUtc(),
      status: TreatmentPlanStatus.values.firstWhere((e) => e.name == row.status),
    );
  }

  Set<CalendarEventId> _linkedEventsFromJson(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return {for (final id in list) CalendarEventId(id as String)};
  }

  Future<void> _upsertSyncedWeightEntry(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveWeightEntry(
      WeightEntry(
        id: WeightEntryId(entityId),
        petId: PetId(payload['petId']! as String),
        amount: WeightAmount(
          value: (payload['value'] as num).toDouble(),
          unit: WeightUnit.values.firstWhere(
            (e) => e.name == payload['unit'],
            orElse: () => WeightUnit.kg,
          ),
        ),
        recordedAt: DateTime.parse(payload['recordedAt']! as String),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedClinicalNote(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveClinicalNote(
      ClinicalNote(
        id: ClinicalNoteId(entityId),
        petId: PetId(payload['petId']! as String),
        author: ParticipantId(payload['authorId']! as String),
        label: ClinicalNoteLabel.fromWire(payload['label']! as String),
        title: payload['title'] as String?,
        body: payload['body']! as String,
        recordedAt: DateTime.parse(payload['recordedAt']! as String),
        linkedEventId: payload['linkedEventId'] == null
            ? null
            : CalendarEventId(payload['linkedEventId']! as String),
        linkedLabResultId: payload['linkedLabResultId'] == null
            ? null
            : LabResultId(payload['linkedLabResultId']! as String),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedLabResult(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    final raw = (payload['analytes'] as List<dynamic>?) ?? const [];
    final analytes = <LabAnalyte>[];
    for (var i = 0; i < raw.length && i < 500; i++) {
      final m = Map<String, Object?>.from(raw[i] as Map);
      analytes.add(
        LabAnalyte(
          name: m['name']! as String,
          valueText: m['valueText']! as String,
          unitText: m['unitText']! as String,
          note: m['note'] as String?,
        ),
      );
    }
    final attachmentRaw = payload['attachmentId'];
    var attachmentId =
        attachmentRaw == null ? null : DocumentId(attachmentRaw as String);
    var missing = payload['attachmentMissing'] == true;
    if (attachmentId != null && await _documentTombstoned(attachmentId)) {
      attachmentId = null;
      missing = true;
    }
    await saveLabResult(
      LabResult(
        id: LabResultId(entityId),
        petId: PetId(payload['petId']! as String),
        title: payload['title']! as String,
        recordedAt: DateTime.parse(payload['recordedAt']! as String),
        clinic: payload['clinic'] as String?,
        analytes: analytes,
        attachmentId: attachmentId,
        attachmentMissing: missing,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedTreatmentPlan(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    final linkedRaw = (payload['linkedEventIds'] as List<dynamic>?) ?? const [];
    await saveTreatmentPlan(
      TreatmentPlanRecord(
        id: TreatmentPlanId(entityId),
        petId: PetId(payload['petId']! as String),
        name: payload['name']! as String,
        instructions: payload['instructions']! as String,
        startsAt: DateTime.parse(payload['startsAt']! as String),
        endsAt: payload['endsAt'] == null
            ? null
            : DateTime.parse(payload['endsAt']! as String),
        status: TreatmentPlanStatus.values.firstWhere(
          (e) => e.name == payload['status'],
        ),
      ),
      linkedEventIds: {
        for (final id in linkedRaw) CalendarEventId(id as String),
      },
      writtenAt: writtenAt,
    );
  }

  Future<void> saveIncident(Incident incident, {DateTime? writtenAt}) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(incident.id.value.isNotEmpty, 'pre: incident id');
    final row = IncidentRowsCompanion.insert(
      id: incident.id.value,
      petId: incident.petId.value,
      authorId: incident.author.value,
      kind: incident.kind.wire,
      occurredAt: incident.occurredAt.toUtc(),
      note: Value(incident.note?.value),
      severity: Value(incident.severity?.wire),
      durationMinutes: Value(incident.durationMinutes),
      durationText: Value(incident.durationText),
      photoDocumentId: Value(incident.photoDocumentId?.value),
      clinicalNoteId: Value(incident.clinicalNoteId?.value),
      writtenAt: at,
    );
    await db.into(db.incidentRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert((await getIncident(incident.id)) != null, 'post: incident saved');
  }

  Future<Incident?> getIncident(IncidentId id) async {
    final row = await (db.select(db.incidentRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    return row == null ? null : _incidentFromRow(row);
  }

  Future<List<Incident>> incidentsFor(PetId petId) async {
    final rows = await (db.select(db.incidentRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [for (final row in rows) _incidentFromRow(row)];
  }

  Future<List<({Incident incident, DateTime writtenAt})>>
      incidentsWithWrittenAt(PetId petId) async {
    final rows = await (db.select(db.incidentRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (incident: _incidentFromRow(row), writtenAt: row.writtenAt.toUtc()),
    ];
  }

  Incident _incidentFromRow(IncidentRow row) {
    final noteRaw = row.note;
    return Incident(
      id: IncidentId(row.id),
      petId: PetId(row.petId),
      author: ParticipantId(row.authorId),
      kind: IncidentKindCode.fromWire(row.kind),
      occurredAt: row.occurredAt.toUtc(),
      note: (noteRaw == null || noteRaw.trim().isEmpty)
          ? null
          : IncidentNote(noteRaw),
      severity:
          row.severity == null ? null : IncidentSeverity.fromWire(row.severity!),
      durationMinutes: row.durationMinutes,
      durationText: row.durationText,
      photoDocumentId:
          row.photoDocumentId == null ? null : DocumentId(row.photoDocumentId!),
      clinicalNoteId:
          row.clinicalNoteId == null ? null : ClinicalNoteId(row.clinicalNoteId!),
    );
  }

  Future<void> _upsertSyncedIncident(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveIncident(
      Incident(
        id: IncidentId(entityId),
        petId: PetId(payload['petId']! as String),
        author: ParticipantId(payload['authorId']! as String),
        kind: IncidentKindCode.fromWire(payload['kind']! as String),
        occurredAt: DateTime.parse(payload['occurredAt']! as String),
        note: () {
          final raw = payload['note'] as String?;
          if (raw == null || raw.trim().isEmpty) return null;
          return IncidentNote(raw);
        }(),
        severity: payload['severity'] == null
            ? null
            : IncidentSeverity.fromWire(payload['severity']! as String),
        durationMinutes: payload['durationMinutes'] as int?,
        durationText: payload['durationText'] as String?,
        photoDocumentId: payload['photoDocumentId'] == null
            ? null
            : DocumentId(payload['photoDocumentId']! as String),
        clinicalNoteId: payload['clinicalNoteId'] == null
            ? null
            : ClinicalNoteId(payload['clinicalNoteId']! as String),
      ),
      writtenAt: writtenAt,
    );
  }

  // --- Hogar product flows (REQ-CARE / REQ-EXP / REQ-SVC / REQ-SYNC-005) ---

  Future<void> saveCareTask(CareTask task, {DateTime? writtenAt}) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(task.id.value.isNotEmpty, 'pre: care task id');
    final row = CareTaskRowsCompanion.insert(
      id: task.id.value,
      petId: task.petId.value,
      title: task.title,
      scheduleHint: Value(task.scheduleHint?.value),
      writtenAt: at,
    );
    await db.into(db.careTaskRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert((await getCareTask(task.id)) != null, 'post: care task saved');
  }

  Future<CareTask?> getCareTask(CareTaskId id) async {
    final row = await (db.select(db.careTaskRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    return row == null ? null : _careTaskFromRow(row);
  }

  Future<List<CareTask>> careTasksFor(PetId petId) async {
    final rows = await (db.select(db.careTaskRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [for (final row in rows) _careTaskFromRow(row)];
  }

  Future<List<({CareTask task, DateTime writtenAt})>> careTasksWithWrittenAt(
    PetId petId,
  ) async {
    final rows = await (db.select(db.careTaskRows)
          ..where((t) => t.petId.equals(petId.value)))
        .get();
    return [
      for (final row in rows)
        (task: _careTaskFromRow(row), writtenAt: row.writtenAt.toUtc()),
    ];
  }

  CareTask _careTaskFromRow(CareTaskRow row) {
    final hint = row.scheduleHint;
    return CareTask(
      id: CareTaskId(row.id),
      petId: PetId(row.petId),
      title: row.title,
      scheduleHint: (hint == null || hint.trim().isEmpty)
          ? null
          : CareTaskScheduleHint(hint),
    );
  }

  Future<void> saveCareTaskCompletion(
    CareTaskCompletion completion, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(completion.id.value.isNotEmpty, 'pre: completion id');
    final row = CareTaskCompletionRowsCompanion.insert(
      id: completion.id.value,
      taskId: completion.taskId.value,
      petId: completion.petId.value,
      completedBy: completion.completedBy.value,
      at: completion.at.toUtc(),
      note: Value(completion.note),
      writtenAt: at,
    );
    await db.into(db.careTaskCompletionRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert(
      (await careTaskCompletionsFor(completion.taskId))
          .any((c) => c.id.value == completion.id.value),
      'post: completion saved',
    );
  }

  Future<List<CareTaskCompletion>> careTaskCompletionsFor(
    CareTaskId taskId,
  ) async {
    final rows = await (db.select(db.careTaskCompletionRows)
          ..where((t) => t.taskId.equals(taskId.value)))
        .get();
    return [for (final row in rows) _careTaskCompletionFromRow(row)];
  }

  Future<List<({CareTaskCompletion completion, DateTime writtenAt})>>
      careTaskCompletionsWithWrittenAt() async {
    final rows = await db.select(db.careTaskCompletionRows).get();
    return [
      for (final row in rows)
        (
          completion: _careTaskCompletionFromRow(row),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  CareTaskCompletion _careTaskCompletionFromRow(CareTaskCompletionRow row) {
    return CareTaskCompletion(
      id: CareTaskCompletionId(row.id),
      taskId: CareTaskId(row.taskId),
      petId: PetId(row.petId),
      completedBy: ParticipantId(row.completedBy),
      at: row.at.toUtc(),
      note: row.note,
    );
  }

  Future<void> _upsertSyncedCareTask(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    final hint = payload['scheduleHint'] as String?;
    await saveCareTask(
      CareTask(
        id: CareTaskId(entityId),
        petId: PetId(payload['petId']! as String),
        title: payload['title']! as String,
        scheduleHint: (hint == null || hint.trim().isEmpty)
            ? null
            : CareTaskScheduleHint(hint),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> _upsertSyncedCareTaskCompletion(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveCareTaskCompletion(
      CareTaskCompletion(
        id: CareTaskCompletionId(entityId),
        taskId: CareTaskId(payload['taskId']! as String),
        petId: PetId(payload['petId']! as String),
        completedBy: ParticipantId(payload['completedBy']! as String),
        at: DateTime.parse(payload['at']! as String),
        note: payload['note'] as String?,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> saveHouseholdCurrency(
    HouseholdCurrencySetting setting, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(setting.householdId.value.isNotEmpty, 'pre: household id');
    assert(setting.currency.trim().isNotEmpty, 'pre: currency');
    final row = HouseholdCurrencyRowsCompanion.insert(
      householdId: setting.householdId.value,
      currency: setting.currency,
      writtenAt: at,
    );
    await db.into(db.householdCurrencyRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert(
      (await getHouseholdCurrency(setting.householdId)) != null,
      'post: currency saved',
    );
  }

  Future<HouseholdCurrencySetting?> getHouseholdCurrency(
    HouseholdId householdId,
  ) async {
    final row = await (db.select(db.householdCurrencyRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return HouseholdCurrencySetting(
      householdId: HouseholdId(row.householdId),
      currency: row.currency,
    );
  }

  Future<({HouseholdCurrencySetting setting, DateTime writtenAt})?>
      householdCurrencyWithWrittenAt(HouseholdId householdId) async {
    final row = await (db.select(db.householdCurrencyRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .getSingleOrNull();
    if (row == null) return null;
    return (
      setting: HouseholdCurrencySetting(
        householdId: HouseholdId(row.householdId),
        currency: row.currency,
      ),
      writtenAt: row.writtenAt.toUtc(),
    );
  }

  Future<void> _upsertSyncedHouseholdCurrency(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveHouseholdCurrency(
      HouseholdCurrencySetting(
        householdId: HouseholdId(entityId),
        currency: payload['currency']! as String,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> saveExpense(Expense expense, {DateTime? writtenAt}) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(expense.id.value.isNotEmpty, 'pre: expense id');
    await db.transaction(() async {
      final row = ExpenseRowsCompanion.insert(
        id: expense.id.value,
        householdId: expense.householdId.value,
        principalAmount: expense.principal.amount.toDouble(),
        currency: expense.principal.currency,
        categoryCode: expense.category.code,
        categoryCustom: Value(expense.category.custom),
        recordedBy: expense.recordedBy.value,
        occurredAt: expense.occurredAt.toUtc(),
        petId: Value(expense.petId?.value),
        note: Value(expense.note),
        writtenAt: at,
      );
      await db.into(db.expenseRows).insert(
            row,
            onConflict: DoUpdate(
              (_) => row,
              where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
            ),
          );
      final stored = await (db.select(db.expenseRows)
            ..where((t) => t.id.equals(expense.id.value)))
          .getSingleOrNull();
      // LWW win stores `at`; rejected older write leaves newer writtenAt.
      final applied = stored != null && !stored.writtenAt.isAfter(at);
      if (!applied) return;
      await (db.delete(db.expenseShareRows)
            ..where((t) => t.expenseId.equals(expense.id.value)))
          .go();
      var i = 0;
      for (final share in expense.shares) {
        if (i >= 100) break;
        i++;
        final shareRow = ExpenseShareRowsCompanion.insert(
          id: '${expense.id.value}-s$i',
          expenseId: expense.id.value,
          participantId: share.participantId.value,
          amount: share.amount.toDouble(),
          writtenAt: at,
        );
        await db.into(db.expenseShareRows).insert(shareRow);
      }
    });
    assert((await getExpense(expense.id)) != null, 'post: expense saved');
  }

  Future<void> deleteExpense(ExpenseId id) async {
    await db.transaction(() async {
      await (db.delete(db.expenseShareRows)
            ..where((t) => t.expenseId.equals(id.value)))
          .go();
      await (db.delete(db.expenseRows)..where((t) => t.id.equals(id.value)))
          .go();
    });
    assert(await getExpense(id) == null, 'post: expense deleted');
  }

  Future<Expense?> getExpense(ExpenseId id) async {
    final row = await (db.select(db.expenseRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    if (row == null) return null;
    final shares = await (db.select(db.expenseShareRows)
          ..where((t) => t.expenseId.equals(id.value)))
        .get();
    return _expenseFromRow(row, shares);
  }

  Future<List<Expense>> expensesForHousehold(HouseholdId householdId) async {
    final rows = await (db.select(db.expenseRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    final result = <Expense>[];
    final limit = rows.length < 5000 ? rows.length : 5000;
    for (var i = 0; i < limit; i++) {
      final row = rows[i];
      final shares = await (db.select(db.expenseShareRows)
            ..where((t) => t.expenseId.equals(row.id)))
          .get();
      result.add(_expenseFromRow(row, shares));
    }
    return result;
  }

  Future<List<({Expense expense, DateTime writtenAt})>>
      expensesWithWrittenAt(HouseholdId householdId) async {
    final rows = await (db.select(db.expenseRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    final result = <({Expense expense, DateTime writtenAt})>[];
    final limit = rows.length < 5000 ? rows.length : 5000;
    for (var i = 0; i < limit; i++) {
      final row = rows[i];
      final shares = await (db.select(db.expenseShareRows)
            ..where((t) => t.expenseId.equals(row.id)))
          .get();
      result.add((
        expense: _expenseFromRow(row, shares),
        writtenAt: row.writtenAt.toUtc(),
      ));
    }
    return result;
  }

  Expense _expenseFromRow(ExpenseRow row, List<ExpenseShareRow> shares) {
    return Expense(
      id: ExpenseId(row.id),
      householdId: HouseholdId(row.householdId),
      principal: MoneyAmount(amount: row.principalAmount, currency: row.currency),
      shares: [
        for (final s in shares)
          ExpenseShare(
            participantId: ParticipantId(s.participantId),
            amount: s.amount,
          ),
      ],
      category: ExpenseCategory(row.categoryCode, custom: row.categoryCustom),
      recordedBy: ParticipantId(row.recordedBy),
      occurredAt: row.occurredAt.toUtc(),
      petId: row.petId == null ? null : PetId(row.petId!),
      note: row.note,
    );
  }

  Future<void> _upsertSyncedExpense(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    final sharePayload = (payload['shares'] as List<dynamic>? ?? const [])
        .cast<Map<String, Object?>>();
    await saveExpense(
      Expense(
        id: ExpenseId(entityId),
        householdId: HouseholdId(payload['householdId']! as String),
        principal: MoneyAmount(
          amount: (payload['principalAmount'] as num).toDouble(),
          currency: payload['currency']! as String,
        ),
        shares: [
          for (final s in sharePayload)
            ExpenseShare(
              participantId: ParticipantId(s['participantId']! as String),
              amount: (s['amount'] as num).toDouble(),
            ),
        ],
        category: ExpenseCategory(
          payload['categoryCode']! as String,
          custom: payload['categoryCustom'] as bool? ?? false,
        ),
        recordedBy: ParticipantId(payload['recordedBy']! as String),
        occurredAt: DateTime.parse(payload['occurredAt']! as String),
        petId: payload['petId'] == null ? null : PetId(payload['petId']! as String),
        note: payload['note'] as String?,
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> saveServiceContact(
    ExternalServiceContact contact, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(contact.id.value.isNotEmpty, 'pre: contact id');
    final row = ServiceContactRowsCompanion.insert(
      id: contact.id.value,
      householdId: contact.householdId.value,
      name: contact.name,
      role: contact.role,
      phone: Value(contact.phone),
      email: Value(contact.email),
      notes: Value(contact.notes),
      bookingUrl: Value(contact.bookingUrl?.value),
      writtenAt: at,
    );
    await db.into(db.serviceContactRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert(
      (await getServiceContact(contact.id)) != null,
      'post: contact saved',
    );
  }

  Future<ExternalServiceContact?> getServiceContact(
    ServiceContactId id,
  ) async {
    final row = await (db.select(db.serviceContactRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    return row == null ? null : _serviceContactFromRow(row);
  }

  Future<List<({ExternalServiceContact contact, DateTime writtenAt})>>
      serviceContactsWithWrittenAt(HouseholdId householdId) async {
    final rows = await (db.select(db.serviceContactRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return [
      for (final row in rows)
        (
          contact: _serviceContactFromRow(row),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  ExternalServiceContact _serviceContactFromRow(ServiceContactRow row) {
    final url = row.bookingUrl;
    return ExternalServiceContact(
      id: ServiceContactId(row.id),
      householdId: HouseholdId(row.householdId),
      name: row.name,
      role: row.role,
      phone: row.phone,
      email: row.email,
      notes: row.notes,
      bookingUrl: (url == null || url.trim().isEmpty)
          ? null
          : OutboundBookingUrl(url),
    );
  }

  Future<void> _upsertSyncedServiceContact(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    final url = payload['bookingUrl'] as String?;
    await saveServiceContact(
      ExternalServiceContact(
        id: ServiceContactId(entityId),
        householdId: HouseholdId(payload['householdId']! as String),
        name: payload['name']! as String,
        role: payload['role']! as String,
        phone: payload['phone'] as String?,
        email: payload['email'] as String?,
        notes: payload['notes'] as String?,
        bookingUrl: (url == null || url.trim().isEmpty)
            ? null
            : OutboundBookingUrl(url),
      ),
      writtenAt: writtenAt,
    );
  }

  Future<void> saveServiceAppointment(
    ServiceAppointment appointment, {
    DateTime? writtenAt,
  }) async {
    final at = (writtenAt ?? DateTime.now()).toUtc();
    assert(appointment.id.value.isNotEmpty, 'pre: appointment id');
    final row = ServiceAppointmentRowsCompanion.insert(
      id: appointment.id.value,
      contactId: appointment.contactId.value,
      householdId: appointment.householdId.value,
      at: appointment.at.toUtc(),
      recordedBy: appointment.recordedBy.value,
      petId: Value(appointment.petId?.value),
      notes: Value(appointment.notes),
      writtenAt: at,
    );
    await db.into(db.serviceAppointmentRows).insert(
          row,
          onConflict: DoUpdate(
            (_) => row,
            where: (old) => old.writtenAt.isSmallerOrEqualValue(at),
          ),
        );
    assert(
      (await getServiceAppointment(appointment.id)) != null,
      'post: appointment saved',
    );
  }

  Future<ServiceAppointment?> getServiceAppointment(
    ServiceAppointmentId id,
  ) async {
    final row = await (db.select(db.serviceAppointmentRows)
          ..where((t) => t.id.equals(id.value)))
        .getSingleOrNull();
    return row == null ? null : _serviceAppointmentFromRow(row);
  }

  Future<List<({ServiceAppointment appointment, DateTime writtenAt})>>
      serviceAppointmentsWithWrittenAt(HouseholdId householdId) async {
    final rows = await (db.select(db.serviceAppointmentRows)
          ..where((t) => t.householdId.equals(householdId.value)))
        .get();
    return [
      for (final row in rows)
        (
          appointment: _serviceAppointmentFromRow(row),
          writtenAt: row.writtenAt.toUtc(),
        ),
    ];
  }

  ServiceAppointment _serviceAppointmentFromRow(ServiceAppointmentRow row) {
    return ServiceAppointment(
      id: ServiceAppointmentId(row.id),
      contactId: ServiceContactId(row.contactId),
      householdId: HouseholdId(row.householdId),
      at: row.at.toUtc(),
      recordedBy: ParticipantId(row.recordedBy),
      petId: row.petId == null ? null : PetId(row.petId!),
      notes: row.notes,
    );
  }

  Future<void> _upsertSyncedServiceAppointment(
    String entityId,
    Map<String, Object?> payload,
    DateTime writtenAt,
  ) async {
    await saveServiceAppointment(
      ServiceAppointment(
        id: ServiceAppointmentId(entityId),
        contactId: ServiceContactId(payload['contactId']! as String),
        householdId: HouseholdId(payload['householdId']! as String),
        at: DateTime.parse(payload['at']! as String),
        recordedBy: ParticipantId(payload['recordedBy']! as String),
        petId: payload['petId'] == null ? null : PetId(payload['petId']! as String),
        notes: payload['notes'] as String?,
      ),
      writtenAt: writtenAt,
    );
  }
}

FilePath _syncedDocumentPath(String entityId, Object? raw) {
  if (raw is String && raw.trim().isNotEmpty) return FilePath(raw);
  return _localDocumentPath(entityId, '');
}

FilePath _localDocumentPath(String entityId, String path) {
  if (path.trim().isNotEmpty) return FilePath(path);
  return FilePath('/cache/$entityId');
}

String _persistDocumentPath(String path) {
  if (path.startsWith('/cache/') ||
      path.startsWith('/listed/') ||
      path.startsWith('/zip/') ||
      path.startsWith('/photos/') ||
      path.startsWith('/docs/')) {
    return '';
  }
  return path;
}
