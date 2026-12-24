# Household web deploy (D3-7=A)

Generic HTTPS static / PaaS hosting. **Vendor brand deferred** (same class as API hosting).

## Build

```bash
cd apps/household_web
flutter pub get
flutter build web --release \
  --dart-define=MURU_API_BASE=https://api.example.com
```

Artifact: `apps/household_web/build/web/` — serve as static files behind HTTPS.

## Env

| Define / env | Purpose |
|:-------------|:--------|
| `MURU_API_BASE` (dart-define) | Dart Frog API origin. When non-empty, household web is **API-first** for login/register/reset/invite and uses `HttpSyncApi` (catalog + `/sync/push` + `/sync/pull` with opaque `Authorization: Bearer hh-…`). When empty, local Drift + `FakeSyncApi`. |
| `MURU_CORS_ORIGINS` | Optional comma-separated allowlist for API CORS. |
| `MURU_HOUSEHOLD_WEB_BASE` | Canonical household web origin for invite/reset email links (default `https://household.muru.app`). |
| `MURU_HOUSEHOLD_AUTH_FILE` | Optional JSON path so caregiver auth survives API restarts (users, invites, password-reset tokens, and session bearer tokens). Keep the file private. Without the file, auth is in-process memory (fine for tests). |
| `MURU_OBJECT_STORE_DIR` | API-only. Private directory for encrypted household file bytes (ADR-0003 / REQ-DOC-005). Household web does not store those bytes. The API needs this directory, `heif-convert` from `libheif-examples`, and `libheif-plugin-libde265` for HEVC HEIC. Back up Postgres `household_file_keys` with the object-store directory (REQ-DOC-008). |

OAuth Google/Apple is **not** configured for household web (D3-6′=A′). Mobile remains the external calendar push client after LWW sync.

## SPA deep links (invite / reset)

Invite and password-reset emails open paths like:

- `https://household.muru.app/invite?token=ml-…`
- `https://household.muru.app/reset?token=…`

Configure the static host so **all non-file routes rewrite to `index.html`** (Flutter Web SPA). Without this, `/invite` and `/reset` return 404 on many CDNs.

Examples (vendor-agnostic):

- Nginx: `try_files $uri $uri/ /index.html;`
- Many PaaS “SPA / single-page app” toggles: enable fallback to `index.html`

## Script

`tool/build_household_web.sh` wraps the release build for CI.
