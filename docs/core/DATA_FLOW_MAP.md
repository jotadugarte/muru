# Data Flow & Side-Effect Map

**Purpose:** Maps how entities mutate and propagate throughout the system. AI agents must consult this document to ensure they do not orphan data or bypass necessary side-effects.

## 1. Primary Data Flow — Household sync (Cimientos + Primer producto)

1. **Mobile (Drift/SQLite)** mutates a local row (User, Household, Participante, Pet profile, feeding, calendar, Salud, local-doc meta, Invite, PlanCatalog cache) and stores per-row `writtenAt`.
2. **Sync client** pushes structured rows with each row’s **persisted** `writtenAt` (never mint push-time). Primer producto entity types include pet, feeding_schedule, feeding_log, calendar_event, medication, vaccine, local_document_meta.
3. **Dart Frog API** validates auth/session, applies **LWW per row** against PostgreSQL using the row's write timestamp/revision, and returns the accepted revision set.
4. **Pull** returns server rows newer than the client's cursor; Drift upserts winners with atomic LWW (`DoUpdate` / CAS on `writtenAt`). The client advances its pull cursor **only after** a row applies successfully.
5. **Plan catalog:** GET from API returns four configurable tiers (seats + local document byte limits); client stores a snapshot. If catalog sync fails, client keeps the **last cached** snapshot (FC-C1) — not fail-closed.
6. **Binary document / photo bytes** stay on-device paths and are never pushed (FC-2=B / REQ-DOC-001).

## 2. Cascading Side Effects

| Trigger Action | Required Side Effect | Mechanism |
|---|---|---|
| Household created by User | Creator Participante with role `owner`; seat quota includes owner | Domain service + Drift/API transaction |
| Invite issued | Magic-link token; delivery ports for email **and** SMS/WhatsApp; code visible on screen | Invite service + delivery ports |
| Invite accepted | Create Participante `member` if User has no household; reject if already in one | Domain invariants + API |
| Local row edited offline | Queued for push; on conflict LWW wins by stored `writtenAt` | Sync client + API LWW |
| Catalog fetch failure | Retain previous PlanCatalog cache | Sync client cache policy |
| Plan pet quota shrinks | Excess pets archived (not deleted); chooser keeps ≤ new max | `PlanDowngradeArchiveUseCase` + Drift `archived` |
| Calendar complete/cancel | Event status updates; Minimal Salud rows retained | Calendar book + repo saves |

## 3. Caching Invalidation Strategy
* **Strategy:** Revision cursors for household entities; PlanCatalog uses last-successful snapshot until a newer GET succeeds.
* **Critical Nodes:** Sync pull/push endpoints; plan-catalog GET; invite accept (must re-check one-household rule); Primer producto push batch bound (≤1000).
