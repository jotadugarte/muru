# Cimientos deploy shape (C7=A)

**Class of hosting:** PaaS / container for `apps/api` (Dart Frog) + **managed PostgreSQL**.

Concrete vendor brands are deferred (C-D3). Required pieces:

1. Container image running `dart_frog` / compiled API on an HTTP port.
2. Managed Postgres with SSL as required by the provider; app uses `POSTGRES_*` env vars.
3. Secrets for email + SMS/WhatsApp delivery providers (C-D2 deferred) injected at runtime.
4. No object storage required for Cimientos (FC-2=B).

5. API Postgres connections default to **SSL required** (`SslMode.require`); local tests may pass `SslMode.disable`.
