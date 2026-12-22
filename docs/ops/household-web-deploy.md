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
| `MURU_API_BASE` | Dart Frog API origin. When non-empty, household web uses `HttpSyncApi` (catalog + sync HTTP). When empty (tests / local widget runs), `FakeSyncApi` is used. |

OAuth Google/Apple is **not** configured for household web (D3-6′=A′). Mobile remains the external calendar push client after LWW sync.

## Script

`tool/build_household_web.sh` wraps the release build for CI.
