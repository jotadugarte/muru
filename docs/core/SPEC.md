# Project Specification (SPEC.md)

> **REQ-ID format:** Use `REQ-[DOMAIN]-[NNN]` for traceability (e.g. `REQ-HOG-001`). Domains for Cimientos: ARCH, HOG, USR, PAR, PET, INV, PLAN, SYNC, AUTH.

## Purpose & Vision

**Müru** is a multi-pet, multi-caregiver household care app (not a marketplace; never diagnoses). Cimientos built the platform and sync base. Primer producto adds full pet profile, multi-schedule feeding, in-app calendar (one-way Google/Apple create+update), minimal Salud, local docs/photos, and archive-on-downgrade.

## Domain Glossary

| Term | Definition | Semantic Meaning |
|------|------------|------------------|
| Hogar / Household | Shared container for pets, members, entitlements | Root aggregate for sync |
| User | Login/account identity (e.g. email) | Same person across devices; ≤1 household |
| Participante | Membership of a User in a Household | Role `owner` or `member`; consumes a seat |
| Mascota / Pet | Minimal pet profile in a Household | Skeleton only in Cimientos |
| Invite | Magic link and/or code to join a Household | Creates `member` Participante on accept |
| PlanCatalog | Remote four-tier entitlement catalog | Configurable limits; cache offline |
| LWW | Last-write-wins per row | Sync conflict rule (C3=A) |

## Core Entities & Relationships

- **Household**: has_many Participantes, Pets, Invites; references plan tier from catalog
- **User**: has_one Participante (at most); identified by UserId + EmailAddress
- **Participante**: belongs_to Household + User; MemberRole owner|member
- **Pet**: belongs_to Household; PetId + SpeciesCode (skeleton)
- **Invite**: belongs_to Household; InviteCode + MagicLinkToken; delivery via email and SMS/WhatsApp
- **PlanCatalog**: server-sourced tiers; client caches snapshot

## Key Workflows & Business Logic

1. **Create household:** User creates Household; becomes owner Participante; seat quota includes owner (REQ-HOG-001, REQ-PAR-001).
2. **Invite:** Owner issues invite; email and SMS/WhatsApp ports called; code on screen (REQ-INV-001).
3. **Accept invite:** Invitee without household becomes member; if already in a household → reject (REQ-USR-001, REQ-INV-001).
4. **Sync:** Push/pull deltas; LWW per row; catalog cache retained on failure (REQ-SYNC-001, REQ-PLAN-001).

## Requirements (Cimientos)

### Architecture
- **REQ-ARCH-001:** Stack and kill list match ADR-0001 (Flutter/Dart, Drift, Dart Frog, PostgreSQL, no JS product runtime).

### Household
- **REQ-HOG-001:** A Household has at least one owner Participante; plan limits come from PlanCatalog, not hard-coded client constants.

### User
- **REQ-USR-001:** A User belongs to at most one Household via Participante; multiple devices of the same User do not consume extra seats.

### Participante
- **REQ-PAR-001:** Roles are `owner` or `member`; seat quota includes the owner; cannot remove the last owner; only owner administers membership.

### Pet
- **REQ-PET-001:** Pet skeleton belongs to exactly one Household (no feeding/calendar/docs flows in Cimientos).
- **REQ-PET-002:** Full docx pet profile fields (photo local, species, physique without breed, age, personality, likes/fears, treats/toys/food, instructions, medical notes) — PP-4=A.
- **REQ-PET-003:** Archive-on-downgrade never hard-deletes pets; chooser keeps active ≤ plan quota; any Participante may archive/restore when seats free — PP-3=A, PP-10.

### Feeding
- **REQ-FEED-001:** Multi-schedule feeding is pet-scoped; completing Pet A never completes Pet B; outcomes ate_all/left_some/did_not_eat + optional note with Participante attribution — PP-6=A.

### Calendar
- **REQ-CAL-001:** In-app calendar supports per-pet and household-only events; kinds medication|vet|vaccine|birthday|generic; statuses pending/done/overdue/cancelled — FC-4=A, PP-7=B.
- **REQ-CAL-002:** Completing/cancelling a calendar reminder never hard-deletes MinimalSalud rows on the pet — PP-11=A.
- **REQ-CAL-003:** One-way push to Google/Apple is create+update only (store external ids); no delete push; inbound deletes do not alter Müru; deny permission keeps in-app calendar working — PP-1=B, PP-8=A.

### Minimal Salud
- **REQ-SAL-001:** Active medications list and upcoming vaccines on pet are records/reminders only; app never diagnoses or changes treatments — PP-9=A+B.

### Local documents
- **REQ-DOC-001:** PDF/JPG/PNG and profile photo stay on device paths; plan StorageBytes limit blocks new adds without forced delete; binary bytes are not synced — PP-5=A, FC-2=B.

### Invite / Auth
- **REQ-INV-001:** Invites support magic link (email and SMS/WhatsApp delivery) and on-screen codes; accept creates member; reject second household; respect plan seats.
- **REQ-AUTH-001:** User session authenticates API sync and invite flows.

### Plan catalog
- **REQ-PLAN-001:** Four configurable tiers from remote catalog; offline clients use last cached snapshot (not fail-closed).

### Sync
- **REQ-SYNC-001:** Revision pull/push with LWW per row for Cimientos entities; documented overwrite behaviour.
- **REQ-SYNC-002:** LWW pull/push covers Primer producto structured entities (profile, feeding, calendar, minimal Salud, document metadata) — not document binary bytes.

---

> **Implementation Deep Dive:** Feature docs may be linked under `docs/features/` as slices land.
