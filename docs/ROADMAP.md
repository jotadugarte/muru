# Project Roadmap

Things done and things left to do. Update this when finishing branches; use `roadmap-manage` to add, prioritize, or catalog items.

**Format:** Use `[x]` for done, `[ ]` for pending. Add `(REQ-ID)` to link to SPEC. Add `— YYYY-MM-DD` for done date. Add `— Branch: name` for in-progress. Add `— Depends on: Item` for dependencies.

---

## Done
- [x] Explore Müru app — discovery locked (session `task_muru-app-foundation`; CONFIRM PLAN / explore 2.1) — 2026-03-11
- [x] Locked product & stack decisions (O1=B local-first+sync; O5=A Flutter/Dart+Drift+API Dart+Postgres; O2=A participant quota includes owner; O4=B four configurable plans; O3=B name **Müru**; FC-1=C magic link+codes; FC-2=B local docs; FC-3=A one household per member; FC-4=A household calendar events; FC-5=A remote plan catalog; FC-6=A TDD; TENSION-1=KEEP B) — 2026-03-11

## In Progress
*(None — `start-task` not launched; waiting on owner handoff from explore)*

## Pending (by priority)
Foundation / `start-task` sequence from locked explore plan (`task_muru-app-foundation`):

1. [ ] ADR + fill architecture anchors (`SYSTEM_ARCHITECTURE.md` / related core docs) from locked stack O5=A — Depends on: Explore locked
2. [ ] Scaffold Flutter app (Android + iOS only; path open for Flutter Web later) — Depends on: ADR + architecture anchors
3. [ ] Core domain model (Hogar, Participante, Mascota, feeding, tasks/cleaning, calendar, health, incidents, expenses, documents, external services, invites/permissions) — Depends on: Flutter scaffold
4. [ ] On-device Drift / SQLite store — Depends on: Domain model
5. [ ] Dart API + PostgreSQL sync server (household sync; TENSION-1 KEEP B) — Depends on: Drift store
6. [ ] Remote plan catalog (four tiers; configurable limits/features; O4=B, FC-5=A) — Depends on: Sync server
7. [ ] Household invitations (magic link + codes; FC-1=C) and one-household-per-member rule (FC-3=A) — Depends on: Sync server
8. [ ] Pet profile + multi-schedule feeding flows (complete on one pet never completes another) — Depends on: Domain + Drift
9. [ ] Calendar flows (per-pet and household-only events; FC-4=A) — Depends on: Domain + Drift
10. [ ] Local-only documents (PDF/JPG/PNG on device; FC-2=B; no object storage) — Depends on: Domain + Drift
11. [ ] Sync round-trip for shared household pets across devices — Depends on: Sync server + invitations
12. [ ] Archive-on-plan-downgrade (never delete pets/data; excess pets archived) — Depends on: Remote plan catalog
13. [ ] Green TDD suite for the foundation plan (FC-6=A); behaviour matrix BM-001…BM-010 as planned — Depends on: Foundation flows above

## Backlog
Deferred from locked explore (D1–D7 and related outs):

- [ ] D1 — Full Family AI (gated / later; plan tier may exist as entitlement key)
- [ ] D2 — Full Family Plus advanced permissions (thin/placeholder OK behind flags for v1)
- [ ] D3 — Web UI (Flutter Web later; same sync API)
- [ ] D4 — Brand/legal hygiene (domains, store listings, Wayuu consultation) — commercial name **Müru** already locked; do not reopen naming
- [ ] D5 — Price validation (docx prices are seed/tentative only)
- [ ] D6 — Real billing / IAP (StoreKit + Play Billing); quota rules already locked without payments
- [ ] D7 — Backup / export of local documents (OS backup and/or in-app export) — parked for v1
- [ ] Post-foundation product flows from locked explore §2 (not in start-task plan): tasks & cleaning UI, history attribution UI, health (meds/vaccines/weight; never diagnose), incidents, shared expenses without double-counting, external service contacts (no in-app booking)
- [ ] Object storage for documents — out of v1 by FC-2=B
- [ ] Finish-branch / Draft PR / QA skill / merge — explicit outs of the explore implementation plan (run only when owner asks)

<!--
Source of truth for this catalog: locked explore report
`docs/muru-explore-task.md` (Project store) + session `task_muru-app-foundation`.
Do not invent scope beyond that lock.
-->
