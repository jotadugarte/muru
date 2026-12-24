# System Architecture & Boundaries

**Purpose:** This document defines the unchangeable technical laws of the project. AI agents are strictly forbidden from proposing or implementing solutions that violate these boundaries unless an explicit Architectural Decision Record (ADR) is approved.

## 1. The Technology Stack
* **Language/Runtime:** Dart 3.x (client + API)
* **Core Framework:** Flutter (Android + iOS; Flutter Web ops admin at `apps/admin`; household caregiver Web at `apps/household_web` — Pending #8 / D3)
* **API Framework:** Dart Frog (Shelf-based) in `apps/api`
* **Primary Database (device / browser):** SQLite via Drift (mobile/native; household web persists in that browser)
* **Primary Database (server):** PostgreSQL (managed)
* **Monorepo layout:** `apps/mobile`, `apps/api`, `apps/admin` (ops Flutter Web catalog editor), `apps/household_web` (caregiver Flutter Web), `packages/` (domain, sync contracts, shared data)
* **Styling/UI Engine:** Flutter widgets / Material or Cupertino as needed for product smoke screens and the ops admin catalog editor

## 2. Architectural Paradigm
* **Design Pattern:** Local-first offline store + revision-based sync (pull/push) with **LWW per row**
* **State Management:** Drift local persistence; sync client reconciles with API revisions
* **API Paradigm:** RESTful JSON over Dart Frog
* **Identity:** `User` (account + password hash) + `Participante` (household membership); one User → at most one Hogar
* **Roles (Cimientos):** Dueño (`owner`) and Miembro (`member`)
* **Invites:** Magic link tokens delivered by email **and** SMS/WhatsApp (canonical URL → household web); invite codes also shown on screen (web or app)
* **Caregiver auth:** Email + password (REQ-AUTH-002); reset via emailed token to household web (REQ-AUTH-003); never reuse AdminUser credentials
* **Plan catalog:** Remote four tiers (configurable limits/features) persisted in PostgreSQL; AdminUser email+password mutates catalog via Dart Frog admin routes + Flutter Web `apps/admin`; product clients cache feature maps and soft-gate keyed features; offline uses last cached snapshot (FC-C1)
* **Admin identity:** `AdminUser` is separate from household `User` / `Participante`; Dueño must not mutate the global catalog

## 3. The "Kill List" (Forbidden Patterns)
*AI Agents MUST NOT use or suggest the following under any circumstances:*
* 🚫 **JavaScript / TypeScript as product runtime:** No React Native, Expo, Node, or JS web app as the Müru client or API. Flutter Web later is Dart, not a JS SPA.
* 🚫 **Hard-coded plan quotas/features in client:** Limits come from the remote catalog (O4=B); do not bake seat counts into UI constants.
* 🚫 **Object storage for documents in Cimientos:** Docs stayed on-device (FC-2=B) in that slice. Household object storage is allowed only under accepted ADR-0003 (Pending #9 / MUR-22): private store beside the API, not Postgres blobs; vendor brand deferred.
* 🚫 **Multi-household membership:** A User may belong to only one Hogar (FC-3=A).
* 🚫 **Field-level merge pretending to be smarter than LWW:** Sync conflicts are LWW per row; document, do not invent CRDTs without an ADR.
* 🚫 **Fat UI beyond locked slice scope:** Cimientos and Primer producto stay within their locked slices; Salud completa adds structured Health records/UI; Incidents adds pet-linked incident records/UI; Admin feature paywall (Done Pending #4) adds ops Flutter Web catalog editor + entitlement soft-gates for closed keys only; **Hogar product flows (Done Pending #5)** adds CareTasks/cleaning, History attribution, shared expenses without double-counting, and external service contacts (no in-app booking); **Backup / export of local documents (Pending #7)** adds OS-backup guidance, ZIP export via share sheet, Documents + Settings entry, and root shell wiring; **D3 household web (Pending #8)** adds `apps/household_web` shell + caregiver password auth + browser-local docs without object storage or web Google/Apple OAuth — do not reopen calendar/feeding/Salud/Incidents/paywall/Hogar/design-handoff/backup except minimal links. **Object storage for documents (Pending #9 / MUR-22)** adds a private household file store beside the API under ADR-0003. Still forbidden without ROADMAP/ADR: real StoreKit/Play Billing (D6), IA advice product, object storage outside ADR-0003, or in-app booking/marketplace.
* 🚫 **Orphan flow Homes:** New caregiver flow Homes shipped in a slice must be reachable from the app entry shell (or an equivalent root navigator) in the same slice; do not leave them only mounted in tests.
* 🚫 **Client-trusted membership admin inputs:** Invite/revoke (and similar membership-admin) flows must load the actor's role and current seat usage from the store/API; never trust client-supplied role or seat-count fields.
* 🚫 **Always-true capability gates with unused actor:** Capability gates that take a participant identity must evaluate the household allow-list (or equivalent membership check); do not hard-code “always allowed” while keeping an unused actor field.
* 🚫 **Non-atomic LWW / process-local sync revisions:** Writes that claim last-write-wins must enforce the write-time comparison in the same persistence statement (or equivalent atomic compare-and-set). Do not mint sync revisions from process-local counters on multi-instance APIs — use a shared store sequence.
* 🚫 **Minting push-time as LWW `writtenAt`:** When pushing synced rows, emit each row’s persisted `writtenAt`. Never substitute the clock time of the push for the stored write time.
* 🚫 **Advancing the pull cursor before a successful apply:** Advance the client pull cursor only after that revision’s row has been applied successfully. On apply failure, leave the cursor so the poison row is retried.
* 🚫 **Postgres without TLS in non-local settings:** API Postgres connections default to SSL required; `SslMode.disable` (or equivalent) is allowed only for explicit local/test configuration.
* 🚫 **Dart `.name` as the sync wire for SPEC enums:** When a domain enum’s SPEC/wire value differs from the Dart identifier (e.g. `diagnosis_record` vs `diagnosisRecord`), encode/decode the explicit wire string everywhere (Drift + push/pull). Do not rely on `.name` alone.
* 🚫 **Side effects after a rejected LWW upsert:** Do not run secondary merges or denormalized updates for a row whose compare-and-set write lost. Re-read the stored `writtenAt` (or equivalent) and only proceed when the upsert actually applied.
* 🚫 **Advancing LWW `writtenAt` on link-only / secondary-index updates:** Updating denormalized link collections (e.g. plan↔event ids) must not rewrite the primary entity’s LWW clock with a related row’s timestamp. Prefer links-only updates that preserve the primary `writtenAt`, or an ADR’d alternative.
* 🚫 **Independent sync types for embedded child rows:** When a parent entity owns LWW and an invariant over children (e.g. shares that must sum to a principal), embed children in the parent wire payload. Do not register a separate pullable/pushable child type that can orphan or rewrite children after a rejected parent LWW.
* 🚫 **Secrets in API bodies or on-screen UI:** Single-use reset or invite secrets must not appear in API response bodies or on-screen UI except on the delivery channel meant to carry them.
* 🚫 **Allowing household-scoped work without proven membership:** Household-scoped API and sync handlers must deny when the session cannot prove the row belongs to that household; a missing household identifier is a deny, not an allow.
* 🚫 **Applying a response that started before a later confirmed change:** A response that began before a later confirmed change must not write back the earlier state. Apply the later confirmed change and ignore the older response.
* 🚫 **Retrying a permanent server rejection as a pending write:** A permanent rejection from the server is not a retryable pending write. Keep the local state and show the rejection. Retry only transient failures.

## 4. Environment & Infrastructure
* **Deployment Target:** iOS/Android app stores for mobile; API on PaaS/container + managed PostgreSQL (vendor brand deferred C-D3); household caregiver web as generic HTTPS static/PaaS (vendor brand deferred D3-7=A; see `docs/ops/household-web-deploy.md`)
* **Secrets Management:** Platform secrets / env for API; delivery provider credentials deferred (C-D2)
* **ADR:** `docs/core/ADRs/0001-cimientos-stack.md`; caregiver password auth `docs/core/ADRs/0002-caregiver-password-auth.md`; household object storage `docs/core/ADRs/0003-object-storage-documents.md`
