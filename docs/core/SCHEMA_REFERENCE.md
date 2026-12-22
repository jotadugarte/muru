# Schema Reference — Cimientos through D3 household web (on-device Drift)

**Source schema:** `packages/muru_data/lib/src/tables.dart`  
**Server sync store:** `apps/api` table `sync_rows` / `sync_meta` (PostgreSQL; see DATA_FLOW_MAP)

Maps physical tables to SPEC entities. Semantic notes from locked explores. Schema version **4** adds Salud completa columns/tables; version **5** adds Incidents; version **6** adds plan catalog `maxPets` + `featuresJson` (Admin feature paywall); version **7** adds CareTask / Expense / Service Hogar tables; version **8** adds `users.password_hash` + password-reset rows (D3 caregiver auth); version **9** adds unique `users.email`.

## users
| Column | Type | Notes |
|--------|------|-------|
| id | text PK | `UserId` |
| email | text **UNIQUE** | `EmailAddress` (schema v9 unique index; login is case-normalized at auth) |
| passwordHash | text | `PasswordHash` wire (salt$hash); empty until set — REQ-AUTH-002 |
| writtenAt | datetime | LWW / sync marker |

**Semantics:** Stable login account with caregiver password; at most one household via `participantes.userId` uniqueness (REQ-USR-001). Email uniqueness prevents a second caregiver account on the same address. Not AdminUser. On household web, Drift persists in that browser only.

## password_reset_rows
| Column | Type | Notes |
|--------|------|-------|
| token | text PK | `PasswordResetToken` |
| userId | text | Target User |
| expiresAt | datetime | Single-use / expiry — REQ-AUTH-003 |
| writtenAt | datetime | |

**Semantics:** Token is emailed to a household-web HTTPS URL. Completing reset writes a new `users.passwordHash`. The token is not returned in API JSON or shown on-screen except from the email link.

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
| archived | bool | Soft-archive on plan downgrade (REQ-PET-003); Salud writes rejected while archived (REQ-SAL-008) |
| preferredWeightUnit | text | `kg` (default) \| `lb` — chart conversion target (REQ-SAL-003, FC-S4=A) |
| writtenAt | datetime | LWW / CAS upsert |

**Semantics:** Cimientos used skeleton fields; Primer producto extends the same table for full profile + archive (REQ-PET-001/002/003); Salud completa adds preferred weight unit.

## feeding_schedule_rows / feeding_log_rows
Pet-scoped schedules and completion logs (`writtenAt` LWW). Log binary/content stays structured metadata only (REQ-FEED-001). `feeding_log` is a Primer producto sync entity type.

## calendar_event_rows
Household/pet events with `linkedMedicationId`, optional `linkedTreatmentPlanId`, external Google/Apple ids, status, `writtenAt` (REQ-CAL-001/002/003, REQ-SAL-006). Saving an applied calendar row may merge the event id onto the plan’s link JSON without advancing the plan’s LWW clock.

## medications / vaccines
Salud records on pet with history states: med `active`\|`suspended`\|`completed` (+ optional dates/note); vaccine `scheduled`\|`applied`\|`skipped` (+ optional `appliedAt`). Active/upcoming lists are filters. Calendar complete/cancel never hard-deletes these rows (REQ-SAL-001/002, REQ-CAL-002).

## weight_entry_rows
Dated weight samples (`value`, `unit`, `recordedAt`, `writtenAt`) per pet (REQ-SAL-003). Sync entity `weight_entry`.

## clinical_note_rows
Human-authored notes with label wire `note`\|`diagnosis_record`\|`procedure`, required `authorId`, optional calendar/lab links (REQ-SAL-004). Sync entity `clinical_note`.

## lab_result_rows
Lab header + `analytesJson` (name/value/unit text rows); optional clinic and health-doc `attachmentId` (REQ-SAL-005). Sync entity `lab_result`. App never interprets high/low.

## treatment_plan_rows
Durable vet-ordered plans (`instructions`, start/end, status) with `linkedEventIdsJson` (REQ-SAL-006). Sync entity `treatment_plan`. Link-only updates preserve `writtenAt`.

## local_document_rows
On-device (or in-browser on household web) doc metadata only (mime, path, size, kind `petDocument`\|`health`\|`profilePhoto`); binary bytes never sync and stay on that device/browser (REQ-DOC-001/002, REQ-WEB-001, FC-2=B, SC-2=A). Health vault = filter on `kind=health`.


## incident_rows
Pet-scoped incident observations with kind wire `vomit`|`diarrhea`|`did_not_eat`|`cough`|`lethargy`|`other`, optional severity `mild`|`moderate`|`severe`, optional duration minutes+text, optional `photoDocumentId` (metadata only), optional soft `clinicalNoteId` (REQ-INC-001…003, REQ-SYNC-004). Photo bytes never sync (FC-2=B).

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
| maxPets | int | Remote active-pet quota (REQ-PLAN-002 / RISK-MAXPETS); default 2 |
| featuresJson | text | JSON map of closed keys `ai` / `plusPermissions` (REQ-PLAN-003); no `pets` stub |
| cachedAt | datetime | Last successful catalog sync |

**Semantics:** Offline reads use last cache (FC-C1); never fail-closed (REQ-PLAN-001/004). Client document store limit and feature soft-gates come from this cache, not UI hard-codes. Missing keyed flag ⇒ false; Salud/Incidents stay unkeyed.

## PostgreSQL sync (API)
- `sync_rows(entity_type, entity_id, payload jsonb, written_at, revision)` PK `(entity_type, entity_id)`
- `sync_meta(id, revision_seq)` — shared sequence for multi-instance APIs
- Upserts apply only when `written_at <= EXCLUDED.written_at` (atomic LWW)
- Primer producto structured types: pet, feeding_schedule, feeding_log, calendar_event, medication, vaccine, local_document_meta (not binary bytes)
- Salud completa structured types: weight_entry, clinical_note, lab_result, treatment_plan (plus extended medication/vaccine/pet/calendar/local_document_meta payloads); never document binary bytes (REQ-SYNC-003)

## PostgreSQL plan catalog + AdminUser (API)
- `plan_tiers(id, max_seats, max_local_document_bytes, max_pets, features jsonb, updated_by, updated_at)` — mutable O4=B catalog; seeded from former hard-coded defaults (REQ-PLAN-002)
- `admin_users(id, email UNIQUE, password_hash, created_at)` — ops operators; passwords salted SHA-256 iterated hashes (REQ-ADMIN-001)
- `admin_sessions(token, admin_user_id FK, created_at)` — bearer tokens for admin write routes
- Public `GET /plan/catalog` reads `plan_tiers` without AdminUser auth
- Admin `POST /admin/login` + `PUT /admin/plan/tiers/:id` require AdminUser session; household Dueño credentials never authorize

## care_task_rows / care_task_completion_rows (Drift schemaVersion 7)

Pet-scoped CareTask + completion attribution. Sync entity types `care_task`, `care_task_completion`. REQ-CARE-001, REQ-SYNC-005.

## household_currency_rows / expense_rows / expense_share_rows

Single household currency; Expense principal + share lines. Sync: `household_currency`, `expense` with **shares embedded** (no separate `expense_share` wire type). Local `expense_share_rows` rewritten only when the expense LWW upsert applies. REQ-EXP-001…003, REQ-SYNC-005.

## service_contact_rows / service_appointment_rows

External contacts + optional appointments (no booking). Sync: `service_contact`, `service_appointment`. REQ-SVC-001/002, REQ-SYNC-005.

History is a **local read-model** (not a synced table). REQ-HIST-001.

