# Data Flow & Side-Effect Map

**Purpose:** Maps how entities mutate and propagate throughout the system. AI agents must consult this document to ensure they do not orphan data or bypass necessary side-effects.

## 1. Primary Data Flow — Household sync (Cimientos through D3 household web)

1. **Caregiver clients** — mobile (Drift/SQLite) and household web (`apps/household_web`, Drift in that browser) — mutate a local row (User, Household, Participante, Pet profile, feeding, calendar, Salud completa entities, Incidents, Hogar CareTask/Expense/Service rows, local-doc meta, Invite, PlanCatalog cache) and store per-row `writtenAt`.
2. **Sync client** pushes structured rows with each row’s **persisted** `writtenAt` (never mint push-time). Entity types include Primer producto sets plus `weight_entry`, `clinical_note`, `lab_result`, `treatment_plan`, `incident`, and Hogar structured types (`care_task`, `care_task_completion`, `household_currency`, `expense` with embedded shares, `service_contact`, `service_appointment`) (REQ-SYNC-002/003/004/005).
3. **Dart Frog API** validates the household session, **denies** any household-scoped row the session cannot prove belongs to that household (missing household id is deny), applies **LWW per row** against PostgreSQL using the row's write timestamp/revision, and returns the accepted revision set.
4. **Pull** returns server rows newer than the client's cursor; Drift upserts winners with atomic LWW (`DoUpdate` / CAS on `writtenAt`). The client advances its pull cursor **only after** a row applies successfully.
5. **Plan catalog:** Public GET from API returns four configurable tiers from PostgreSQL (`maxSeats`, `maxLocalDocumentBytes`, `maxPets`, closed `features` map, `maxFileSizeBytes`, `uploadPaceFiles`, `uploadPaceWindowMinutes`). Client stores a snapshot including features and household-file caps. If catalog sync fails, client keeps the **last cached** snapshot (FC-C1) — not fail-closed.
6. **Admin catalog mutate:** Flutter Web `apps/admin` authenticates as AdminUser (email+password) → admin session token → PUT tier flags/limits. Household User/Dueño paths never write the global catalog (REQ-ADMIN-001).
7. **Soft-gate:** After a successful catalog sync, mobile and household web read cached features; keyed `ai` / `plusPermissions` false ⇒ hide/disable entry and keep data (REQ-PLAN-004). Unkeyed Salud/Incidents stay open.
8. **Household file bytes** upload over HTTPS to a private object/file store beside the API after household encryption. Download decrypts for a signed-in member of that household. Metadata stays LWW; bytes are not pull/push synced (REQ-DOC-001/005/008, ADR-0003). The phone may keep a local copy; household web always downloads on open. First online after the change uploads leftover local files. Postgres holds `household_file_meta` and `household_file_keys`, not bytes.
9. **Household document backup/export:** Guidance says files live in Müru on every device; phone OS backup is extra (REQ-DOC-004). ZIP export decrypts readable PDFs/photos for the signed-in member, with the existing share caution (REQ-DOC-003). Phone with internet downloads missing household files into the ZIP; offline phone ZIP uses local files and warns if some are missing. Household web ZIP needs internet. Missing files are skipped with warn; no in-app import; temp ZIP bytes do not inflate a document store budget.
10. **Caregiver password (D3):** Create/accept account sets a password on app and web (REQ-AUTH-002). Login with email+password issues an opaque household session. Forgot-password emails a single-use token to household web; completing reset writes a new `PasswordHash` (REQ-AUTH-003). Reset/invite secrets travel on the delivery channel only.
11. **Household web calendar (D3-6′=A′):** Web CalendarEvent CRUD syncs via LWW. Google/Apple one-way push stays on mobile after sync (REQ-CAL-003 / REQ-WEB-001).

## 2. Cascading Side Effects

| Trigger Action | Required Side Effect | Mechanism |
|---|---|---|
| Household created by User | Creator Participante with role `owner`; seat quota includes owner | Domain service + Drift/API transaction |
| Invite issued | Magic-link token; delivery ports for email **and** SMS/WhatsApp; code visible on screen; canonical URL opens household web | Invite service + delivery ports |
| Invite accepted | Invitee sets a password; create Participante `member` if User has no household; reject if already in one | Domain invariants + API (REQ-AUTH-002) |
| Caregiver login | Verify `PasswordHash`; issue opaque household session; never authorize AdminUser routes | Caregiver hasher + session (REQ-AUTH-002) |
| Password reset requested | Email single-use token to household web; API/UI do not echo the token | Reset flow (REQ-AUTH-003) |
| Web calendar saved | Persist CalendarEvent locally and queue LWW sync; do not call Google/Apple ports | Household web calendar bridge (REQ-WEB-001) |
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

## D3 household caregiver web

1. `apps/household_web` authenticates with caregiver email+password (same User store as mobile; AdminUser stays separate).
2. Shell menu opens Done caregiver modules; local Drift + same LWW sync API as mobile (REQ-WEB-001).
3. Household files list from metadata; open always downloads from the private store; add/delete/replace need internet; the browser does not keep a durable copy. Invite/reset links land on household web HTTPS.

## Object storage for documents (Pending #9 / MUR-22)

1. Signed-in household member POSTs `/household/files` with document id, pet id, MIME, kind, and bytes. API checks membership, archived-pet view-only, per-plan max file size, MIME/HEIC conversion, and per-person upload pace.
2. API encrypts with the household key (created once and stored in `household_file_keys`) and writes ciphertext to the private object store. First successful store of the same DocumentId wins.
3. GET `/household/files` lists that household’s stored files for a signed-in member. GET `/household/files/:id` requires a household session, loads metadata, decrypts, and returns bytes. A member of another household, a removed member, or an AdminUser is denied.
4. DELETE `/household/files/:id` removes metadata and the object. No Müru trash. Lab rows stay if a lab PDF is deleted. The attachment is marked missing only after a successful household file list no longer includes that file. That mark advances the lab `writtenAt`, so an older sync pull cannot restore the attachment.
5. Admin edits catalog numbers only.

