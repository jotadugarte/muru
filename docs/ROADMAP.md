# Project Roadmap

Things done and things left to do. Update this when finishing branches; use `roadmap-manage` to add, prioritize, or catalog items.

**Format:** Use `[x]` for done, `[ ]` for pending. Add `(REQ-ID)` to link to SPEC. Add `— YYYY-MM-DD` for done date. Add `— Branch: name` for in-progress. Add `— Depends on: Item` for dependencies.

---

## Done
- [x] **Cimientos** — platform & sync base (ADR, Flutter+Drift, Dart Frog LWW sync, catalog cache, invites) — 2026-12-11 — Branch: cursor/cimientos-foundation-ac7d
- [x] Explore Müru app — discovery locked (session `task_muru-app-foundation`; CONFIRM PLAN / explore 2.1) — 2026-03-11
- [x] Locked product & stack decisions (O1=B local-first+sync; O5=A Flutter/Dart+Drift+API Dart+Postgres; O2=A participant quota includes owner; O4=B four configurable plans; O3=B name **Müru**; FC-1=C magic link+codes; FC-2=B local docs; FC-3=A one household per member; FC-4=A household calendar events; FC-5=A remote plan catalog; FC-6=A TDD; TENSION-1=KEEP B) — 2026-03-11
- [x] **Primer producto** — pet profile/archive, feeding, calendar (+ fake Google/Apple ports), minimal Salud, local docs, Drift+LWW sync, Flutter UI (REQ-PET/FEED/CAL/SAL/DOC/SYNC) — 2026-12-11 — Branch: cursor/primer-producto-555d — Depends on: Cimientos
- [x] **Salud completa** — weight charts, clinical notes, labs, treatment plans, med/vaccine history, health vault, LWW sync (REQ-SAL-002…008 / REQ-SYNC-003) — 2026-12-11 — Branch: cursor/salud-completa-d4c9 — Depends on: Primer producto — PR #6
- [x] **Incidents** — quick pet-linked incident records (vomit, diarrhea, did-not-eat, cough, etc.), optional Salud bridge, feeding prompt, Drift v5 + LWW, Flutter es/en l10n (REQ-INC-001…005 / REQ-SYNC-004) — 2026-12-11 — Branch: cursor/incidencias-d4e5 — Depends on: Salud completa — PR #8
- [x] **Plan catalog admin + remote feature paywall flags** (REQ-PLAN-002…004; REQ-ADMIN-001) — Postgres mutable catalog; AdminUser email+password; Flutter Web `apps/admin` catalog editor; clients cache feature maps + soft-gate `ai` / `plusPermissions` — 2026-12-11 — Branch: cursor/admin-feature-paywall-5e58 — Depends on: Incidents — PR #10
- [x] **Hogar product flows** — CareTasks & cleaning, History attribution, shared expenses without double-counting, external service contacts (no in-app booking); Drift schema v7 + LWW (`REQ-CARE` / `REQ-HIST` / `REQ-EXP` / `REQ-SVC` / `REQ-SYNC-005`) — 2026-12-11 — Branch: cursor/hogar-product-flows-c345 — Depends on: Plan catalog admin / paywall — PR #11
- [x] **Design handoff PNG screens** — Complete mobile caregiver UI (all Done flow Homes) + admin web; happy/empty/error layout placeholders; PDF catalog with Spanish Ñata blurbs; ScreenCatalog + BM-060…065 — 2026-12-12 — Branch: cursor/design-handoff-png-71b5 — Depends on: Hogar product flows — PR #13

## In Progress
- [ ] **Backup / export of local documents** — Branch: cursor/backup-export-4d94 — start-task hands-off (Pending #7)

## Pending (by priority)

1. *(done — Primer producto)*
2. *(done — Salud completa)*
3. *(done — Incidents)*
4. *(done — Plan catalog admin + remote feature paywall flags; see Done)*
   - Parked as Pending during Incidents explore (2026-12-11) as INC-PAY; delivered as Pending #4
   - Related Backlog: D3 household Web UI, D6 Real billing/IAP (this item is entitlement/flag admin + ops Flutter Web, not store billing / household Web)
5. *(done — Hogar product flows; see Done)*
   - Promoted from Backlog on explore framing lock (2026-12-11); delivered as Pending #5
   - Related outs stay Backlog: D1–D7, object storage, in-app booking / marketplace
6. *(done — Design handoff PNG screens; see Done)*
   - Promoted from owner framing on explore lock (2026-12-11); explore session `task_design-handoff-png`
   - Related outs stay Backlog: D3 household Web UI, D6 Real billing/IAP (stays last among Backlog product), object storage, in-app booking / marketplace, AI advice product
7. **Backup / export of local documents** (OS backup and/or in-app export under FC-2=B) — Depends on: Design handoff PNG screens — explore session `task_backup-export` (MUR-18) — Branch: cursor/backup-export-4d94
   - Promoted from Backlog D7 on explore framing lock (2026-12-21); SPEC LOCKED; start-task in progress
   - D6 Real billing/IAP stays last among Backlog product and out of this slice
   - Related outs stay Backlog unless pulled: D3 household Web UI, D6 IAP, object storage, in-app booking / marketplace, AI advice product

## Backlog
Deferred from locked explore (D1–D7 and related outs):

- [ ] D1 — Full Family AI (gated / later; plan tier may exist as entitlement key)
- [ ] D2 — Full Family Plus advanced permissions (thin/placeholder OK behind flags for v1)
- [ ] D3 — Web UI (Flutter Web later; same sync API) — **not** pulled into Pending #7; judge caregiver-web parity in explore without shipping full D3 unless owner promotes
- [ ] D4 — Brand/legal hygiene (domains, store listings, Wayuu consultation) — commercial name **Müru** already locked; do not reopen naming
- [ ] D5 — Price validation (docx prices are seed/tentative only)
- [ ] D6 — Real billing / IAP (StoreKit + Play Billing); quota rules already locked without payments — stays last among Backlog product work
- [ ] *(promoted → Pending #7)* D7 — Backup / export of local documents (OS backup and/or in-app export) — MUR-18 explore in progress
- [ ] *(promoted → Pending #5)* Post-foundation product flows from locked explore §2: tasks & cleaning UI, history attribution UI, shared expenses without double-counting, external service contacts (no in-app booking)
- [ ] *(promoted → Pending #6)* Design handoff PNG screens — complete mobile caregiver UI + admin web; happy/empty/error; PNGs + PDF catalog; capture existing Flutter UI
- [ ] Object storage for documents — out of v1 by FC-2=B
- [ ] Finish-branch / Draft PR / QA skill / merge — explicit outs of the explore implementation plan (run only when owner asks)

<!--
Source of truth for this catalog: locked explore report
`docs/muru-explore-task.md` (Project store) + session `task_muru-app-foundation`.
Do not invent scope beyond that lock.
-->
