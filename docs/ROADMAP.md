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
- [x] **Backup / export of local documents** — OS backup guidance + in-app ZIP export (household/per-pet), share sheet, Documents + Settings, root shell; REQ-DOC-003/004; BM-066…072 — 2026-12-21 — Branch: cursor/backup-export-4d94 — Depends on: Design handoff PNG screens — PR #14
- [x] **D3 — Household caregiver Web UI** — `apps/household_web`; caregiver password auth; same LWW sync API; browser-local docs; REQ-AUTH-002/003, REQ-WEB-001; BM-073…078 — 2026-12-21 — Branch: cursor/d3-household-web-d7c1 — Depends on: Design handoff PNG screens; Backup/export — PR #15
- [x] **Object storage for documents** (MUR-22) — private household file store beside the API; caregiver app and household web; REQ-DOC-001…009; ADR-0003; BM-079…087 — 2026-12-24 — Branch: cursor/object-storage-7ebc — Depends on: D3 household caregiver Web UI — PR #16

## In Progress
- *(none)*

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
   - Related outs stay Backlog: in-app booking / marketplace, AI advice product, D1/D2/D4/D5
7. *(done — Backup / export of local documents; see Done)*
   - Promoted from Backlog D7 on explore framing lock (2026-12-21); delivered as Pending #7 — PR #14
8. *(done — D3 household caregiver Web UI; see Done)*
   - Promoted from Backlog D3 on explore lock (2026-12-21); delivered as Pending #8 — PR #15
   - Owner order 2026-12-21: finish D3 before object storage / admin follow-up / D6
9. *(done — Object storage for documents / MUR-22; see Done)*
10. [ ] **Admin web follow-ups** (beyond catalog MVP: audit UI / admin RBAC / shared web infra polish, etc.) — ops `apps/admin` already ships; out of D3 explore — Depends on: after object-storage explore per owner order (or parallel only if owner reorders)
11. [ ] **D6 — Real billing / IAP** (StoreKit + Play Billing) — **last among Pending product** work (owner 2026-12-21); quota rules already locked without payments

## Backlog
Deferred from locked explore (D1–D7 and related outs):

- [ ] D1 — Full Family AI (gated / later; plan tier may exist as entitlement key)
- [ ] D2 — Full Family Plus advanced permissions (thin/placeholder OK behind flags for v1)
- [ ] *(promoted → Pending #8)* D3 — Household caregiver Web UI — explore `task_d3-household-web`
- [ ] *(promoted → Pending #10)* Admin web follow-ups — out of D3 explore; after MUR-22 per owner order
- [ ] D4 — Brand/legal hygiene (domains, store listings, Wayuu consultation) — commercial name **Müru** already locked; do not reopen naming
- [ ] D5 — Price validation (docx prices are seed/tentative only)
- [ ] *(promoted → Pending #11)* D6 — Real billing / IAP — last among Pending product
- [ ] *(promoted → Pending #7 Done)* D7 — Backup / export of local documents — delivered PR #14 (2026-12-21)
- [ ] *(promoted → Pending #5)* Post-foundation product flows from locked explore §2: tasks & cleaning UI, history attribution UI, shared expenses without double-counting, external service contacts (no in-app booking)
- [ ] *(promoted → Pending #6)* Design handoff PNG screens — complete mobile caregiver UI + admin web; happy/empty/error; PNGs + PDF catalog; capture existing Flutter UI
- [ ] *(promoted → Pending #9 / MUR-22)* Object storage for documents — explore+ADR after D3; not in D3 build (D3-4=A)
- [ ] Finish-branch / Draft PR / QA skill / merge — explicit outs of the explore implementation plan (run only when owner asks)

<!--
Source of truth for this catalog: locked explore report
`docs/muru-explore-task.md` (Project store) + session `task_muru-app-foundation`.
Do not invent scope beyond that lock.
-->
