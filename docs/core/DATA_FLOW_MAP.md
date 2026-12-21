# Data Flow & Side-Effect Map

**Purpose:** Maps how entities mutate and propagate throughout the system. AI agents must consult this document to ensure they do not orphan data or bypass necessary side-effects.

## 1. Primary Data Flow — Household sync (Cimientos through Hogar product flows)

1. **Mobile (Drift/SQLite)** mutates a local row (User, Household, Participante, Pet profile, feeding, calendar, Salud completa entities, Incidents, Hogar CareTask/Expense/Service rows, local-doc meta, Invite, PlanCatalog cache) and stores per-row `writtenAt`.
2. **Sync client** pushes structured rows with each row’s **persisted** `writtenAt` (never mint push-time). Entity types include Primer producto sets plus `weight_entry`, `clinical_note`, `lab_result`, `treatment_plan`, `incident`, and Hogar structured types (`care_task`, `care_task_completion`, `household_currency`, `expense` with embedded shares, `service_contact`, `service_appointment`) (REQ-SYNC-002/003/004/005).
3. **Dart Frog API** validates auth/session, applies **LWW per row** against PostgreSQL using the row's write timestamp/revision, and returns the accepted revision set.
4. **Pull** returns server rows newer than the client's cursor; Drift upserts winners with atomic LWW (`DoUpdate` / CAS on `writtenAt`). The client advances its pull cursor **only after** a row applies successfully.
5. **Plan catalog:** Public GET from API returns four configurable tiers from PostgreSQL (`maxSeats`, `maxLocalDocumentBytes`, `maxPets`, closed `features` map). Client stores a snapshot including features. If catalog sync fails, client keeps the **last cached** snapshot (FC-C1) — not fail-closed.
6. **Admin catalog mutate:** Flutter Web `apps/admin` authenticates as AdminUser (email+password) → admin session token → PUT tier flags/limits. Household User/Dueño paths never write the global catalog (REQ-ADMIN-001).
7. **Soft-gate:** After a successful catalog sync, mobile reads cached features; keyed `ai` / `plusPermissions` false ⇒ hide/disable entry and keep data (REQ-PLAN-004). Unkeyed Salud/Incidents stay open.
8. **Binary document / photo bytes** stay on-device paths and are never pushed (FC-2=B / REQ-DOC-001/002). Health vault docs share the same byte budget; only metadata syncs.
9. **Local document backup/export (Pending #7):** OS backup inclusion keeps bytes on-device for phone restore (REQ-DOC-004). In-app export builds an unencrypted ZIP of local docs (household or per-pet) and egresses via the system share sheet (REQ-DOC-003); missing files are skipped with warn; no in-app import; temp ZIP bytes do not inflate the document store budget.

## 2. Cascading Side Effects

| Trigger Action | Required Side Effect | Mechanism |
|---|---|---|
| Household created by User | Creator Participante with role `owner`; seat quota includes owner | Domain service + Drift/API transaction |
| Invite issued | Magic-link token; delivery ports for email **and** SMS/WhatsApp; code visible on screen | Invite service + delivery ports |
| Invite accepted | Create Participante `member` if User has no household; reject if already in one | Domain invariants + API |
| Local row edited offline | Queued for push; on conflict LWW wins by stored `writtenAt` | Sync client + API LWW |
| Catalog fetch failure | Retain previous PlanCatalog cache (features + limits) | Sync client cache policy (FC-C1) |
| Admin updates tier flags/limits | Postgres `plan_tiers` row updated; next public GET / client sync observes | AdminAuth session + PlanCatalogStore |
| Keyed feature flag → false | Soft-gate entry; retain local payloads; no delete | `FeatureSoftGate` / mobile flow (REQ-PLAN-004) |
| Plan pet quota shrinks | Excess pets archived (not deleted); chooser keeps ≤ new max | `PlanDowngradeArchiveUseCase` + Drift `archived` |
| Calendar complete/cancel | Event status updates; Salud rows and treatment plans retained (not hard-deleted/mutated by completion) | Calendar book + repo saves |
| Calendar saved with `linkedTreatmentPlanId` (LWW win) | Merge event id into plan `linkedEventIdsJson` without advancing plan `writtenAt` | `saveCalendarEvent` + links-only merge |
| Treatment plan saved | Backfill link ids from calendar rows that already reference the plan | `saveTreatmentPlan` |
| Salud write on archived pet | Rejected until restore | `SaludWriteGate` (REQ-SAL-008) |
| Incident write / INC-3 bridge on archived pet | Rejected until restore | `IncidentWriteGate` → Salud gate (REQ-INC-005) |
| Incident delete with linked ClinicalNote | Unlink `clinicalNoteId`; keep note | Domain `IncidentBook.delete` (REQ-INC-003) |
| Feeding `didNotEat` | Optional dismissible prompt to create `did_not_eat` Incident | `FeedingDidNotEatIncidentPrompt` (REQ-INC-004) |
| Expense LWW upsert wins | Rewrite local `expense_share_rows` to match embedded shares | `saveExpense` only when applied `writtenAt` matches (REQ-EXP-001/003) |
| Expense LWW upsert loses | Leave winner principal + shares untouched | No share rewrite after rejected CAS |
| Expense delete | Remove shares in the same local transaction | Drift transaction (REQ-EXP-003) |
| CareTask / Expense / Service write on archived pet (where pet-scoped) | Rejected until restore | Domain gates (REQ-CARE-002) |

## 3. Caching Invalidation Strategy
* **Strategy:** Revision cursors for household entities; PlanCatalog uses last-successful snapshot until a newer GET succeeds.
* **Critical Nodes:** Sync pull/push endpoints; plan-catalog GET; invite accept (must re-check one-household rule); Primer producto push batch bound (≤1000).

## Hogar product flows (Done Pending #5)

1. Mobile mutates CareTask / Expense / ServiceContact / ServiceAppointment via Drift (`CimientosRepository`).
2. `SyncClient.pushHogar` / pull applies LWW for `hogarStructured` entity types (REQ-SYNC-005). History feed aggregates local source rows (read-only; not pushed).
3. Expense delete removes shares in one local transaction before sync of remaining state.

