# QA Profile — Müru

Project-owned. Not synced by agentic:guild updates.

## Project
- **Product kind:** Mobile app + backend API (Cimientos monorepo)
- **Framework / language:** Flutter/Dart (mobile), Dart Frog + PostgreSQL (API), Drift/SQLite on device
- **User interface:** Yes (Flutter). API has no UI.

## Running it
- **Start command (mobile):** `cd apps/mobile && flutter run` (simulator/device; owner-local)
- **Start command (API):** `cd apps/api && dart_frog dev` with Postgres env
- **Where QA runs:** Headless test runner on the cloud VM for widget/unit/API tests; iOS/Android simulators and real devices are **owner-local**
- **Cloud agent can run:** `dart test` / `flutter test` / architecture check against fakes or local Postgres. Cannot run `integration_test/` or Maestro / device UI.
- **Owner must run:** Any simulator/device visual checks, deep-link OS handling, real email/SMS providers
- **Test data:** In-memory Drift (`MuruDatabase.memory()`), `FakeEmailDelivery` / `FakeSmsDelivery`, `FakeSyncApi`; API tests use Postgres DB `muru_test` user `muru`
- **Reset:** Recreate memory DB per test; `SyncStore.resetForTests()` for API
- **Accounts / roles (names only):** `owner` (Dueño), `member` / `u-join` (Miembro). No passwords in QA.
- **Required env var names:** `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` (API only; tests may hardcode local test DSN)

## Tests
- **QA test command:** Temporary folder `tmp/qa/` — e.g. `flutter test tmp/qa/` from `apps/mobile`, and/or shell scripts under `tmp/qa/` that call package tests. Never add QA temps into the regular suite permanently.
- **Screenshots:** `tmp/qa-screenshots/` (gitignored; never commit)
- **First surfaces to cover:** Architecture acceptance; create household; invite code + delivery ports; accept invite / reject second household; sync push/pull + LWW; plan catalog cache on failure; API health + catalog
- **Locales:** none for Cimientos

## Limits
- **Never touch:** production databases, real user accounts, live email/SMS providers, billing/IAP, other tenants’ data
- **Forbidden actions:** sending real messages, charging cards, deleting production records, changing product code during a QA pass

## Completion gate (with code review)
Work that went through code review is **not complete** until authorized review findings are applied or explicitly accepted **and** the Quality / Pre-Flight commands in `docs/ai/code_review_prompt.md` (QA-001…015 automated suite / full check) have been re-run green after those fixes. See `docs/ai/code_review_prompt.md` rule 8.
