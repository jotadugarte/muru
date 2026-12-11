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
