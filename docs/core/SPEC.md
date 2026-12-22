# Project Specification (SPEC.md)

> **REQ-ID format:** Use `REQ-[DOMAIN]-[NNN]` for traceability (e.g. `REQ-HOG-001`). Domains for Cimientos: ARCH, HOG, USR, PAR, PET, INV, PLAN, SYNC, AUTH.

## Purpose & Vision

**Müru** is a multi-pet, multi-caregiver household care app (not a marketplace; never diagnoses). Cimientos built the platform and sync base. Primer producto adds full pet profile, multi-schedule feeding, in-app calendar (one-way Google/Apple create+update), minimal Salud, local docs/photos, and archive-on-downgrade. **Salud completa** extends Salud with weight history/charts, clinical note records, labs, treatment-plan records, med/vaccine history states, and a health-tagged local document vault — still records only.

## Domain Glossary

| Term | Definition | Semantic Meaning |
|------|------------|------------------|
| Hogar / Household | Shared container for pets, members, entitlements | Root aggregate for sync |
| User | Login/account identity (email + caregiver password) | Same person across devices; ≤1 household; password stored only as `PasswordHash` |
| PasswordHash | Salted caregiver password digest | Never stores or logs the raw password; distinct from AdminUser hashes |
| PasswordResetToken | Single-use emailed reset secret | Opens household web reset URL; not shown in API JSON or on-screen UI |
| Participante | Membership of a User in a Household | Role `owner` or `member`; consumes a seat |
| Mascota / Pet | Minimal pet profile in a Household | Skeleton only in Cimientos |
| Invite | Magic link and/or code to join a Household | Creates `member` Participante on accept |
| PlanCatalog | Remote four-tier entitlement catalog | Configurable limits; cache offline |
| LWW | Last-write-wins per row | Sync conflict rule (C3=A) |

## Core Entities & Relationships

- **Household**: has_many Participantes, Pets, Invites; references plan tier from catalog
- **User**: has_one Participante (at most); identified by UserId + EmailAddress; credential is `PasswordHash` (REQ-AUTH-002)
- **PasswordResetToken**: belongs_to User; single-use; delivered by email to household web (REQ-AUTH-003)
- **Participante**: belongs_to Household + User; MemberRole owner|member
- **Pet**: belongs_to Household; PetId + SpeciesCode (skeleton)
- **Invite**: belongs_to Household; InviteCode + MagicLinkToken; delivery via email and SMS/WhatsApp
- **PlanCatalog**: server-sourced tiers; client caches snapshot

## Key Workflows & Business Logic

1. **Create household:** User sets a caregiver password, creates Household; becomes owner Participante; seat quota includes owner (REQ-HOG-001, REQ-PAR-001, REQ-AUTH-002).
2. **Invite:** Owner issues invite; email and SMS/WhatsApp ports called; code on screen; canonical magic link opens household web (REQ-INV-001).
3. **Accept invite:** Invitee sets a password and, if without household, becomes member; if already in a household → reject (REQ-USR-001, REQ-INV-001, REQ-AUTH-002).
4. **Login / reset:** Email+password issues AuthSession on app or web; forgot-password emails a single-use token to household web (REQ-AUTH-002, REQ-AUTH-003).
5. **Sync:** Push/pull deltas; LWW per row; household-scoped handlers deny rows the session cannot prove; catalog cache retained on failure (REQ-SYNC-001, REQ-PLAN-001, REQ-AUTH-001).
6. **Household web:** `apps/household_web` shell reaches all Done caregiver modules; document bytes stay in that browser; web calendar CRUD syncs and does not call Google/Apple push ports (REQ-WEB-001).

## Requirements (Cimientos)

### Architecture
- **REQ-ARCH-001:** Stack and kill list match ADR-0001 (Flutter/Dart, Drift, Dart Frog, PostgreSQL, no JS product runtime).

### Household
- **REQ-HOG-001:** A Household has at least one owner Participante; plan limits come from PlanCatalog, not hard-coded client constants.

### User
- **REQ-USR-001:** A User belongs to at most one Household via Participante; multiple devices of the same User do not consume extra seats.

### Participante
- **REQ-PAR-001:** Roles are `owner` or `member`; seat quota includes the owner; cannot remove the last owner; only owner administers membership.

### Pet
- **REQ-PET-001:** Pet skeleton belongs to exactly one Household (no feeding/calendar/docs flows in Cimientos).
- **REQ-PET-002:** Full docx pet profile fields (photo local, species, physique without breed, age, personality, likes/fears, treats/toys/food, instructions, medical notes) — PP-4=A.
- **REQ-PET-003:** Archive-on-downgrade never hard-deletes pets; chooser keeps active ≤ plan quota; any Participante may archive/restore when seats free — PP-3=A, PP-10.

### Feeding
- **REQ-FEED-001:** Multi-schedule feeding is pet-scoped; completing Pet A never completes Pet B; outcomes ate_all/left_some/did_not_eat + optional note with Participante attribution — PP-6=A.

### Calendar
- **REQ-CAL-001:** In-app calendar supports per-pet and household-only events; kinds medication|vet|vaccine|birthday|generic; statuses pending/done/overdue/cancelled — FC-4=A, PP-7=B.
- **REQ-CAL-002:** Completing/cancelling a calendar reminder never hard-deletes MinimalSalud rows on the pet — PP-11=A.
- **REQ-CAL-003:** One-way push to Google/Apple is create+update only (store external ids); no delete push; inbound deletes do not alter Müru; deny permission keeps in-app calendar working — PP-1=B, PP-8=A.

### Minimal Salud
- **REQ-SAL-001:** Active medications list and upcoming vaccines on pet are records/reminders only; app never diagnoses or changes treatments — PP-9=A+B.

### Salud completa
- **REQ-SAL-002:** Medication rows carry states `active` | `suspended` | `completed` (with applied/ended dates + optional note); vaccine rows carry `scheduled` | `applied` | `skipped`; “active meds” and “upcoming vaccines” are filters over the same rows — SC-6=A. Completing/cancelling a CalendarEvent still never hard-deletes Salud rows — PP-11=A; REQ-CAL-002.
- **REQ-SAL-003:** WeightEntry stores dated WeightAmount (value + unit; kg default, lb allowed). Chart series converts samples to the pet’s preferred unit; no ideal-weight / percentile advice — SC-3=A, FC-S4=A, FC-S5=A (custom Flutter chart; no new chart package).
- **REQ-SAL-004:** ClinicalNote is a human-authored record with label `note` | `diagnosis_record` | `procedure` (extensible), required author Participante, optional links to CalendarEvent and/or LabResult; app never auto-generates a diagnosis — SC-5=A.
- **REQ-SAL-005:** LabResult has title, date, optional clinic, and LabAnalyte rows (name/value/unit as text, optional note); optional health LocalDocument attachment; app never interprets high/low — SC-4=A.
- **REQ-SAL-006:** TreatmentPlanRecord is a durable vet-ordered plan (name, instructions, start/end, status active|ended). Optional CalendarEvents may link to a plan; completing/cancelling a linked event never deletes or mutates the plan; app never auto-adjusts dose/instructions — SC-7=A.
- **REQ-SAL-007:** LocalDocument supports category/kind `general` (petDocument) | `health` | `profilePhoto`; health vault is a filter over the same store and byte budget; binaries stay on device — SC-2=A, FC-2=B, REQ-DOC-001.
- **REQ-SAL-008:** Archived pets: Salud reads allowed; Salud writes rejected until restore — FC-S1=B. Any Participante may edit Salud on active pets — FC-S2=A. No plan-tier gate for Salud completa — FC-S3=A.

### Local documents
- **REQ-DOC-001:** PDF/JPG/PNG and profile photo stay on device paths; plan StorageBytes limit blocks new adds without forced delete; binary bytes are not synced — PP-5=A, FC-2=B.
- **REQ-DOC-002:** Health-tagged LocalDocuments share the plan byte budget and sync metadata only (never bytes) — SC-2=A, FC-2=B.
- **REQ-DOC-003:** Any active Participante may export local documents (all plan tiers) as an unencrypted ZIP via the system share sheet: whole-household default and per-pet scope; care warning on share; clear minimal empty/error; share-sheet cancel is neutral; missing on-device files are skipped with a warn (not a hard fail of the whole package); no in-app import in this slice — BE-1=C, BE-2=A, BE-4=A, BE-6=A, BE-7=AB, BE-8=A, BE-9=A, BE-10=A, BE-11=A, BE-FC-6=A.
- **REQ-DOC-004:** OS backup inclusion is configured so device backups can retain on-device document bytes, with short in-app guidance that must not imply server/cloud sync of binaries; guidance + export appear beside Documents and on a minimal Settings screen — BE-5=B, BE-12=C, BE-FC-1=A, FC-2=B.

### Invite / Auth
- **REQ-INV-001:** Invites support magic link (email and SMS/WhatsApp delivery) and on-screen codes; accept creates member; reject second household; respect plan seats. Canonical invite magic-link URL opens household caregiver web (`apps/household_web`); on-screen codes work on web or mobile; mobile deep links may coexist — D3-8=A, D3-FC-4=A. Invite delivery copy tells the invitee to open in the browser.
- **REQ-AUTH-001:** User session authenticates API sync and invite flows.
- **REQ-AUTH-002:** Household `User` accounts require a password at create/accept (app and web). Passwords are stored only as `PasswordHash` (never raw). Login with email+password issues an AuthSession. Extends FC-1 (magic link/codes remain for invite delivery). Hasher and store are **distinct** from AdminUser — household credentials must never authorize admin catalog routes — D3-3=B, ADR-0002.
- **REQ-AUTH-003:** Caregiver password reset uses a single-use token emailed to a household-web HTTPS URL; completing reset sets a new PasswordHash — D3-FC-1=A.
- **REQ-WEB-001:** Household caregiver Flutter Web lives at `apps/household_web`, uses the same LWW sync API as mobile, navigates all Done caregiver modules via a shell menu, keeps LocalDocument bytes in that browser only (FC-2=B), and must **not** invoke Google/Apple calendar push ports (web CalendarEvent CRUD syncs; mobile pushes after LWW) — D3-1=A, D3-2=A, D3-4=A, D3-5=A, D3-6′=A′, D3-7=A.

### Plan catalog
- **REQ-PLAN-001:** Four configurable tiers from remote catalog; offline clients use last cached snapshot (not fail-closed).
- **REQ-PLAN-002:** Plan catalog is mutable in PostgreSQL (seeded from former hard-coded defaults). Public `GET` plan catalog reads the DB without AdminUser auth. Admin write APIs update tier feature flags and numeric limits (`maxSeats`, `maxLocalDocumentBytes`, `maxPets`) — PAY-4=A, PAY-6=A, RISK-MAXPETS.
- **REQ-PLAN-003:** Closed feature-key vocabulary for v1 is `{ai, plusPermissions}`. For keyed modules, a missing key in a valid catalog snapshot means the feature is off (false). Modules with no key in the vocabulary remain ungated (Salud FC-S3=A; Incidents INC-5d=A). The obsolete always-true `pets` stub is not part of the closed vocabulary — PAY-3=A, PAY-8=A.
- **REQ-PLAN-004:** When a keyed feature flag becomes false, clients soft-gate: hide/disable entry to that surface and retain user data (no delete). Seat/pet/doc limit shrinks reuse existing archive-on-downgrade / doc-ceiling rules (REQ-PET-003, REQ-DOC-001). Clients observe catalog changes after the next successful sync; FC-C1 keeps the last snapshot if fetch fails — PAY-7=A.

### Admin
- **REQ-ADMIN-001:** Catalog mutation requires an **AdminUser** (ops operator), authenticated with email + password (hashed server-side). Household User / Dueño credentials must not authorize global catalog writes. First AdminUser is created via migration/env seed (RISK-BOOTSTRAP). Flutter Web ops console lives at `apps/admin` (catalog editor MVP only; no audit UI / admin RBAC screens) — PAY-5=B, PAY-5b=B, PAY-1=B, PAY-1b=A, PAY-2=A.


### Incidents
- **REQ-INC-001:** Incident is a pet-scoped, time-stamped caregiver observation with required `occurredAt`, author Participante, and kind wire code from `{vomit, diarrhea, did_not_eat, cough, lethargy, other}`; kind `other` requires a note. Observational only — never diagnoses or mutates Medication / Vaccine / TreatmentPlan / LabResult / WeightEntry as a side effect of create/edit/delete — INC-2=A′, KINDS, PP-9 / REQ-SAL-001.
- **REQ-INC-002:** Core save is valid without advanced fields. Optional advanced: severity `mild`|`moderate`|`severe`, durationMinutes and/or durationText, optional photo LocalDocument/PhotoRef under FC-2=B (bytes on device) — INC-1=AB, SEV, DURATION.
- **REQ-INC-003:** Optional “también en Salud” (default unchecked) creates a human ClinicalNote with label `note` only (never `diagnosis_record`) and soft-links `clinicalNoteId`; deleting the Incident unlinks and **keeps** the note; never auto-writes meds/plans/labs/weight — INC-3=B, INC-5b=A, REQ-SAL-004.
- **REQ-INC-004:** When a feeding log outcome is `didNotEat`, the UI may prompt to also create an Incident kind `did_not_eat`; acceptance creates the incident; declining leaves only the feeding log; never silent auto-create — INC-4=D, REQ-FEED-001.
- **REQ-INC-005:** Any Participante may create/edit/delete Incidents on active pets (PP-10). Archived pets: reads OK; writes and INC-3 bridge rejected until restore (FC-S1). No plan-tier Incidents paywall in this slice (INC-5d=A; INC-PAY deferred). L10n message keys for kinds/severity/UI in locales `es`+`en` — INC-5a=A, INC-5b=A, INC-L10N=A, LOCALES.


### Care tasks (Hogar product flows)
- **REQ-CARE-001:** CareTask is pet-scoped with required PetId, optional schedule hint, and completion log attributed to a Participante; completing pet A never completes pet B; suggestion chips are optional and never required — HF-2=A, HF-FC-5=A.
- **REQ-CARE-002:** Any Participante may create/edit/complete/delete CareTasks on active pets; archived pets reject CareTask writes; reads of past completions remain allowed — HF-6=A.

### History attribution (Hogar product flows)
- **REQ-HIST-001:** HouseholdHistoryEntry is a cross-cutting **read-only** feed aggregating day-to-day household events (feeding completions, incident creates/updates, calendar completions, CareTask completions, Expense records, service appointments) with what/who/when/notes attribution from source author fields — HF-3=A, HF-FC-8.
- **REQ-HIST-002:** Default History feed excludes bulk Salud chart/labs/treatment-plan edit noise; opt-in clinical filter returns ClinicalNote notes only; shortcuts to weight/labs are navigation hooks, not feed dumps; never diagnoses — HF-3b=A, HF-FC-10, PP-9.

### Expenses (Hogar product flows)
- **REQ-EXP-001:** Expense has one principal MoneyAmount (amount + currency) counted **once** in household totals; explicit ExpenseShare lines must sum to the principal; optional pet link; seed + custom categories; one-time expenses only in this slice (recurrence deferred) — HF-4=A, HF-FC-2, HF-FC-4=A, HF-FC-6=defer.
- **REQ-EXP-002:** Household currency setting is required before the first Expense; MVP enforces a single active household currency (currency field kept future-ready; no multi-currency/FX) — HF-4b=A, HF-FC-3=A.
- **REQ-EXP-003:** Any Participante may CRUD Expenses; archived pets reject pet-linked Expense writes; deleting an Expense removes its shares in one local transaction — HF-6=A, HF-FC-2.

### External services (Hogar product flows)
- **REQ-SVC-001:** ExternalServiceContact stores name, role/type, phone/email/notes; optional ServiceAppointment (datetime, optional pet, notes); optional booking URL is outbound-only (no in-app booking/checkout/marketplace) — HF-5=A, HF-FC-1=park.
- **REQ-SVC-002:** Any Participante may CRUD contacts/appointments; archived pets reject pet-linked appointment writes; appointments may appear in History; never auto-sync appointments to CalendarEvent in this slice — HF-6=A, HF-FC-1=park.

### Sync
### Sync
- **REQ-SYNC-001:** Revision pull/push with LWW per row for Cimientos entities; documented overwrite behaviour.
- **REQ-SYNC-002:** LWW pull/push covers Primer producto structured entities (profile, feeding, calendar, minimal Salud, document metadata) — not document binary bytes.
- **REQ-SYNC-003:** LWW pull/push covers Salud completa structured entities (weight entries, clinical notes, lab results/analytes, treatment plans + event links, extended med/vaccine state, health document metadata) — not document binary bytes.
- **REQ-SYNC-004:** LWW pull/push covers Incident structured rows (kind/severity wire codes, optional clinicalNoteId, photo metadata only) — never photo/document binary bytes (FC-2=B, INC-5c=A).
- **REQ-SYNC-005:** LWW pull/push covers Hogar product-flow structured entities (CareTask + completions, Expense + shares, household currency setting, ExternalServiceContact, ServiceAppointment) — History is a local read-model (not a synced table); never document binary bytes (FC-2=B, HF-7=A).

---

> **Implementation Deep Dive:** Feature docs may be linked under `docs/features/` as slices land.
