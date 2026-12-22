# ADR-0002 — Household caregiver password authentication

## Status
Accepted (D3 explore lock D3-3=B / start-task)

## Context
Cimientos locked FC-1=C (magic link + invite codes) without a caregiver password. AdminUser already uses email+password (REQ-ADMIN-001). Owner requires that creating a household account on **app or web** sets a password (symmetric), while invites may still use magic link/codes for delivery.

## Decision
1. Add `PasswordHash` for household `User` (Drift `users.password_hash`); never store raw passwords.
2. Implement a **CaregiverPasswordHasher** separate from `AdminPasswordHasher` / `admin_users`.
3. Signup / invite accept must set a password; login with email+password issues `AuthSession` (REQ-AUTH-001/002).
4. Password reset: emailed single-use token → `apps/household_web` URL (REQ-AUTH-003).
5. Household credentials must never authorize admin catalog mutations.

## Consequences
- FC-1 is extended (invite delivery remains magic link/codes; account credential adds password).
- Mobile and `apps/household_web` both implement password signup/login.
- Object storage and admin web product follow-ups stay out of D3.
