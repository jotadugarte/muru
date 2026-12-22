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

| Define | Purpose |
|:-------|:--------|
| `MURU_API_BASE` | Dart Frog API origin. When non-empty, household web uses `HttpSyncApi` (catalog + `/sync/push` + `/sync/pull` with `Authorization: Bearer hh-…`) and exchanges credentials via `/auth/*` for API sessions. When empty (tests / local widget runs), `FakeSyncApi` is used. |
| `MURU_CORS_ORIGINS` | Optional comma-separated allowlist for API CORS (defaults include `https://household.muru.app` and localhost). |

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
