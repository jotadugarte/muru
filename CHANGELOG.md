# Changelog

## Unreleased

### Added
- **Backup / export of local documents** (Pending #7): OS backup guidance (no Müru cloud claim) + in-app ZIP export of local docs (household default and per-pet) via system share sheet; Documents + Settings entry and root shell; household Participante gate; REQ-DOC-003/004; BM-066…072; domain `ExportPackage` / ZIP builder (skip missing + warn).
- **Design handoff** (Pending #6): ScreenCatalog of caregiver flow Homes + admin; 48 layout-placeholder PNGs (happy/empty/error + prompt/stub); PDF catalog with Spanish briefs for designer Ñata; purpose strips, bottom nav, and explicit error cards (Reintentar/Cerrar); BM-060…065 automated tests under `apps/mobile/test/design_handoff/` + admin PNG presence.
- **Hogar product flows** (Pending #5): CareTasks + completions with participante attribution; household History read-model (day-to-day feed + opt-in clinical filter); shared Expenses with embedded shares (no double-counting; currency gate); ExternalService contacts + appointments (outbound URL only, no booking); Drift schema v7; client/API LWW (`REQ-SYNC-005`); Flutter flows + es/en l10n (`REQ-CARE` / `REQ-HIST` / `REQ-EXP` / `REQ-SVC`).
- **Admin feature paywall** (Pending #4): Postgres-backed mutable plan catalog (`maxSeats`, `maxLocalDocumentBytes`, `maxPets`, closed features `ai` / `plusPermissions`); AdminUser email+password with bootstrap seed; Dart Frog admin login/write routes + CORS; Flutter Web `apps/admin` catalog editor; Drift schema v6 feature cache; mobile soft-gates; SPEC REQ-PLAN-002…004 / REQ-ADMIN-001; BM-040…049.
- **Incidents** slice: pet-scoped Incident records with kind wire codes (`vomit`|`diarrhea`|`did_not_eat`|`cough`|`lethargy`|`other`), optional severity/duration/photo meta (FC-2=B), optional “también en Salud” ClinicalNote `note` bridge, feeding `didNotEat` prompt, Drift schema v5, client/API LWW (`REQ-SYNC-004`), Flutter Incidents flow + es/en l10n scaffold (`REQ-INC-001…005`).
- **Salud completa** slice: med/vaccine history states, weight entries + preferred-unit custom line chart (no chart package), clinical notes (`diagnosis_record` wire), structured labs, treatment plans with LWW-safe calendar links, health-tagged local document vault, archived-pet Salud read-only, Drift schema v4, client/API LWW for new structured entity types (`REQ-SYNC-003`), Flutter `SaludCompletaHome`.
- **Primer producto** slice: full pet profile + archive-on-downgrade, pet-scoped feeding schedules/logs, in-app calendar with one-way Google/Apple push ports (in-memory fakes), minimal Salud (meds/vaccines), local document metadata with catalog byte limits, Drift LWW CAS sync (including `feeding_log` + calendar medication links), Flutter `PrimerProductoHome` entry.
- Plan catalog cache field `maxLocalDocumentBytes` (FC-C1) so document store limits come from cache, not UI hard-codes.
- **Cimientos** platform & sync base: Flutter/Dart monorepo (`apps/mobile`, `apps/api`), Drift on-device store, Dart Frog + PostgreSQL LWW sync, remote plan catalog cache (FC-C1), household invites (magic link email+SMS ports + on-screen codes), architecture ADR-0001 and core docs, QA profile.

### Changed
- Sync push emits persisted `writtenAt`; pull cursor advances only after successful apply. Empty photo paths round-trip without sentinel values.
