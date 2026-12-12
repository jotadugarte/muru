# Behaviour Matrix

**Purpose:** Traceable behaviours for finish-branch coverage checks. Status values: `planned`, `automated`, `manual-only`, `n/a`.

| ID | Preconditions | Steps | Expected result | Layer | Requirement | Test path | Status |
|----|---------------|-------|-----------------|-------|-------------|-----------|--------|
| BM-001 | App installed; no household | Create User + Household as owner | Household exists; creator is Dueño; seat quota includes owner | domain / mobile | O2=A; C4=A; C6=A | packages/muru_domain/test/domain_invariants_test.dart | automated |
| BM-002 | Owner in household under plan seat limit | Owner creates invite (code + magic link ports) | Invite issued; email and SMS/WhatsApp delivery ports invoked; code visible | api / mobile | FC-1=C; C5=A+C | packages/muru_auth/test/invite_auth_test.dart | automated |
| BM-003 | Valid invite; invitee User not in any household | Accept invite | Invitee becomes Miembro of that household only | domain / api | FC-3=A; C6=A | packages/muru_auth/test/invite_auth_test.dart | automated |
| BM-004 | User already in household A | Attempt accept invite to household B | Rejected with clear error; still only in A | domain / api | FC-3=A; C4=A | packages/muru_auth/test/invite_auth_test.dart | automated |
| BM-005 | Two devices same User; local Drift changes | Sync pull/push with revision tokens | Both devices converge; same UserId does not consume extra seats | sync | O1=B; O2=A; C3=A; C8=KEEP | packages/muru_sync/test/client_sync_test.dart | automated |
| BM-006 | Two offline editors change same row | Both push; server LWW | One revision wins per row; loser overwritten; behaviour documented | sync / api | C3=A | apps/api/test/api_sync_test.dart | automated |
| BM-007 | Plan catalog previously synced; API catalog unreachable | Client reads entitlements | Last cached catalog used (not fail-closed) | mobile / sync | FC-5=A; FC-C1=cache; O4=B | packages/muru_sync/test/client_sync_test.dart | automated |
| BM-008 | Miembro (not Dueño) | Attempt invite or revoke member | Denied; only Dueño administers membership | domain / api | C6=A | packages/muru_auth/test/invite_auth_test.dart | automated |
| BM-009 | Pet skeleton in household | Second participant syncs | Pet visible on both devices after sync | sync / mobile | O1=B; C8=KEEP | packages/muru_sync/test/client_sync_test.dart | automated |
| BM-010 | Cimientos build | Inspect stack / kill list | Flutter+Dart+Drift+Dart Frog+Postgres; no JS product runtime | docs / architecture | O5=A; C1=A; C2=A | tool/check_architecture.dart | automated |
| BM-011 | Pet in household | Save full docx profile fields (no breed) | Profile persisted with photo path + medical notes | domain / data | PP-4=A; REQ-PET-002 | packages/muru_domain/test/pet_profile_archive_test.dart; packages/muru_data/test/primer_producto_persistence_test.dart | automated |
| BM-012 | Two pets with feeding schedules | Complete feeding on Pet A | Pet B schedule remains incomplete; outcome + Participante recorded | domain | PP-6=A; REQ-FEED-001 | packages/muru_domain/test/feeding_isolation_test.dart | automated |
| BM-013 | Calendar event + MinimalSalud med on same pet | Complete/cancel calendar reminder | Salud medication/vaccine rows still present | domain | PP-11=A; REQ-CAL-002 | packages/muru_domain/test/calendar_pp11_test.dart | automated |
| BM-014 | Google/Apple permission granted | Create then edit in-app calendar event | External create+update ids stored; delete push list empty | domain | PP-1=B; PP-8=A; REQ-CAL-003 | packages/muru_domain/test/external_calendar_test.dart | automated |
| BM-015 | External calendar deleted in Google | Inbound delete notification | Müru event unchanged (inbound_delete=no) | domain | PP-8=A; REQ-CAL-003 | packages/muru_domain/test/external_calendar_test.dart | automated |
| BM-016 | Plan pet quota shrinks | Any Participante runs chooser | Excess pets archived not deleted; restore when seats free | domain | PP-3=A; PP-10; REQ-PET-003 | packages/muru_domain/test/plan_downgrade_use_case_test.dart | automated |
| BM-017 | Local docs near plan byte limit | Add PDF that would exceed | Add blocked; existing docs retained (no forced delete); binary not synced | domain | PP-5=A; FC-2=B; REQ-DOC-001 | packages/muru_domain/test/local_document_test.dart | automated |
| BM-018 | Two devices offline edit product rows | Push/pull LWW | Devices converge on profile/calendar/med metadata | sync / api | REQ-SYNC-002 | packages/muru_sync/test/primer_producto_client_sync_test.dart; apps/api/test/primer_producto_sync_test.dart | automated |
| BM-019 | Primer producto Flutter surface | Save profile, feeding, vet push, Salud, local doc | Status transitions and persisted feeding/salud rows | mobile | REQ-PET-002; REQ-FEED-001; REQ-CAL-003; REQ-SAL-001; REQ-DOC-001 | apps/mobile/test/primer_producto_flow_test.dart | automated |
| BM-020 | Minimal Salud ledger | Attempt diagnose or treatment change | Guardrail exception; records-only behaviour | domain | PP-9=A+B; REQ-SAL-001 | packages/muru_domain/test/minimal_salud_test.dart | automated |
