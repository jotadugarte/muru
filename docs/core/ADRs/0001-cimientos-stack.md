# ADR-0001: Cimientos platform stack (O5=A, C1–C8)

**Status:** Accepted  
**Date:** 2026-12-11

## Context and problem statement

Müru needs a local-first multi-caregiver household app with day-one sync. Cimientos must lock the platform stack so agents do not invent runtimes, sync semantics, or identity models.

## Decision drivers

- Locked explore: O5=A Flutter/Dart + Drift/SQLite + Dart API + PostgreSQL; no JavaScript product runtime.
- Locked Cimientos: C1 monorepo, C2 Dart Frog, C3 revision sync + LWW per row, C4 User+Participante, C5 magic link email and SMS/WhatsApp, C6 owner|member, C7 PaaS + managed Postgres, C8 keep sync day 1.
- FC-C1: remote plan catalog uses last cached copy offline.

## Considered options

1. **Flutter + Dart Frog + Drift + PostgreSQL monorepo** – single-language stack, mobile-first, sync API without a JS runtime.
2. **Flutter + Go API** – split language; rejected (O5 locked A).
3. **Local-only / no server in v1** – rejected (TENSION-1 KEEP B, C8 KEEP).

## Decision outcome

**Chosen option:** Flutter + Dart Frog + Drift + PostgreSQL monorepo (`apps/` + `packages/`).

Sync uses revision pull/push with last-write-wins (LWW) per row. Identity is User (account) plus Participante (membership); one User → one Hogar. Invites use magic link delivery via email and SMS/WhatsApp plus on-screen codes. Roles are Dueño and Miembro. Hosting class is PaaS/container with managed PostgreSQL (concrete vendor deferred). Plan catalog is remote with offline cache.

### Positive consequences

- One language across client, domain, and API.
- Clear kill list for agents (no JS product runtime).
- Sync conflict behaviour is explicit (LWW), testable, and documented.

### Negative consequences

- LWW can overwrite offline field-level edits without merge.
- Day-one server dependency (PaaS + Postgres) before real invites/sync work in production.
- Two delivery channels for magic links increase operational surface.

## More information

- Explore report: Project store `docs/muru-cimientos-explore.md`
- Behaviour matrix: `docs/core/BEHAVIOUR_MATRIX.md` (BM-001…BM-010)
- Related locks: O1=B, O2=A, O3=B, O4=B, FC-1=C, FC-3=A, FC-5=A, FC-6=A
