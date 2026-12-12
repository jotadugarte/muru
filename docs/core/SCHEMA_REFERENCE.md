# Schema Reference — Cimientos (on-device Drift)

**Source schema:** `packages/muru_data/lib/src/tables.dart`  
**Server sync store:** `apps/api` table `sync_rows` / `sync_meta` (PostgreSQL; see DATA_FLOW_MAP)

Maps physical tables to SPEC entities. Semantic notes from locked Cimientos explore.

## users
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `UserId` |
| email | text | `EmailAddress` |
| writtenAt | datetime | LWW / sync marker |

**Semantics:** Stable login account; at most one household via `participantes.userId` uniqueness (REQ-USR-001).

## households
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `HouseholdId` |
| ownerUserId | text | Creator / anchor Dueño |
| writtenAt | datetime | |

**Semantics:** Root sync aggregate; plan limits come from catalog cache, not hard-coded columns (REQ-HOG-001).

## participantes
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `ParticipantId` |
| householdId | text | |
| userId | text **UNIQUE** | Enforces one User → one Hogar |
| role | text | `owner` \| `member` |
| writtenAt | datetime | |

**Semantics:** Seat quota includes owner; only owner administers membership (REQ-PAR-001).

## pets
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `PetId` |
| householdId | text | |
| species | text | `SpeciesCode` |
| name | text | |
| physique, ageLabel, personality, likes, fears, treatsToysFood, careInstructions, medicalNotes | text | Primer producto profile fields (defaults `''`) |
| photoPath | text | Device-local path; empty means no photo (never invent a sentinel on sync) |
| archived | bool | Soft-archive on plan downgrade (REQ-PET-003) |
| writtenAt | datetime | LWW / CAS upsert |

**Semantics:** Cimientos used skeleton fields; Primer producto extends the same table for full profile + archive (REQ-PET-001/002/003).

## feeding_schedule_rows / feeding_log_rows
Pet-scoped schedules and completion logs (`writtenAt` LWW). Log binary/content stays structured metadata only (REQ-FEED-001). `feeding_log` is a Primer producto sync entity type.

## calendar_event_rows
Household/pet events with `linkedMedicationId`, external Google/Apple ids, status, `writtenAt` (REQ-CAL-001/002/003).

## medications / vaccines
Minimal Salud records on pet; calendar complete/cancel never hard-deletes these rows (REQ-SAL-001, REQ-CAL-002).

## local_document_rows
On-device doc metadata only (mime, path, size, kind); binary bytes never sync (REQ-DOC-001, FC-2=B).

## invite_rows
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `InviteId` |
| householdId | text | |
| code | text | `InviteCode` (also shown on screen) |
| writtenAt | datetime | |

**Semantics:** Consumed (deleted) on accept; magic-link token is delivery-layer, not a column (REQ-INV-001).

## plan_catalog_cache
| Column | Type | Notes |
|--------|------|-------|
| tier | text PK | `PlanTier` name |
| maxSeats | int | Configurable seat limit |
| maxLocalDocumentBytes | int | Local doc byte ceiling (default 5 MiB Free smoke); FC-C1 |
| cachedAt | datetime | Last successful catalog sync |

**Semantics:** Offline reads use last cache (FC-C1); never fail-closed (REQ-PLAN-001). Client document store limit comes from this cache, not a UI hard-code.

## PostgreSQL sync (API)
- `sync_rows(entity_type, entity_id, payload jsonb, written_at, revision)` PK `(entity_type, entity_id)`
- `sync_meta(id, revision_seq)` — shared sequence for multi-instance APIs
- Upserts apply only when `written_at <= EXCLUDED.written_at` (atomic LWW)
- Primer producto structured types: pet, feeding_schedule, feeding_log, calendar_event, medication, vaccine, local_document_meta (not binary bytes)
