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
| name | text | Display only in Cimientos |
| writtenAt | datetime | Client upsert uses LWW on this |

**Semantics:** Skeleton only — no feeding/calendar/docs flows here (REQ-PET-001).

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
| cachedAt | datetime | Last successful catalog sync |

**Semantics:** Offline reads use last cache (FC-C1); never fail-closed (REQ-PLAN-001).

## PostgreSQL sync (API)
- `sync_rows(entity_type, entity_id, payload jsonb, written_at, revision)` PK `(entity_type, entity_id)`
- `sync_meta(id, revision_seq)` — shared sequence for multi-instance APIs
- Upserts apply only when `written_at <= EXCLUDED.written_at` (atomic LWW)
