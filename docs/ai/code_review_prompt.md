# Code Review Prompt — Müru

## Project rules
1. Respect `docs/core/SYSTEM_ARCHITECTURE.md` and ADR-0001 (Flutter/Dart, Drift, Dart Frog, PostgreSQL; no JS product runtime).
2. Domain concepts use value objects from `muru_domain` (no raw strings for ids/emails/roles in new public APIs).
3. Sync conflicts are LWW per row; do not invent field-level merge without an ADR.
4. One User → one Household; seat quota includes the owner; only Dueño invites.
5. Plan limits come from remote catalog / cache (FC-C1); do not hard-code quotas in UI.
6. Prefer small functions (≤60 lines), bounded loops, pre/post assertions on mutations (CbC).
7. Do not invent sentinel values (e.g. fake paths) for empty optional synced fields; round-trip the real value, including empty.
8. Work is not complete until every authorized review finding is applied (or explicitly accepted) **and** the project QA/check suite from this prompt has been re-run green after those fixes.

## Quality / Pre-Flight commands
- Architecture: `dart run tool/check_architecture.dart`
- Domain: `cd packages/muru_domain && dart test`
- Data: `cd packages/muru_data && dart test`
- Sync: `cd packages/muru_sync && dart test`
- Auth: `cd packages/muru_auth && dart test`
- API: `cd apps/api && dart test` (requires local Postgres `muru_test`)
- Mobile: `cd apps/mobile && flutter test`

## Review focus
Authorization/membership gates, sync LWW correctness, invite delivery ports (email AND SMS), catalog cache on failure, and absence of Primer producto scope creep.
