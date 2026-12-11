# Data Flow & Side-Effect Map

**Purpose:** Maps how entities mutate and propagate throughout the system. AI agents must consult this document to ensure they do not orphan data or bypass necessary side-effects.

## 1. Primary Data Flow — Household sync (Cimientos)

1. **Mobile (Drift/SQLite)** mutates a local row (User, Household, Participante, Pet skeleton, Invite, PlanCatalog cache) and bumps a local revision marker.
2. **Sync client** builds a push delta of rows newer than the last acknowledged server revision.
3. **Dart Frog API** validates auth/session, applies **LWW per row** against PostgreSQL using the row's write timestamp/revision, and returns the accepted revision set.
4. **Pull** returns server rows newer than the client's cursor; Drift upserts winners with per-row `writtenAt` LWW. Server push uses a shared `revision_seq` and conditional upsert (`written_at <= EXCLUDED.written_at`) so LWW is atomic under concurrency.
5. **Plan catalog:** GET from API returns four configurable tiers; client stores a snapshot. If catalog sync fails, client keeps the **last cached** snapshot (FC-C1) — not fail-closed.

## 2. Cascading Side Effects

| Trigger Action | Required Side Effect | Mechanism |
|---|---|---|
| Household created by User | Creator Participante with role `owner`; seat quota includes owner | Domain service + Drift/API transaction |
| Invite issued | Magic-link token; delivery ports for email **and** SMS/WhatsApp; code visible on screen | Invite service + delivery ports |
| Invite accepted | Create Participante `member` if User has no household; reject if already in one | Domain invariants + API |
| Local row edited offline | Queued for push; on conflict LWW wins | Sync client + API LWW |
| Catalog fetch failure | Retain previous PlanCatalog cache | Sync client cache policy |

## 3. Caching Invalidation Strategy
* **Strategy:** Revision cursors for household entities; PlanCatalog uses last-successful snapshot until a newer GET succeeds.
* **Critical Nodes:** Sync pull/push endpoints; plan-catalog GET; invite accept (must re-check one-household rule).
