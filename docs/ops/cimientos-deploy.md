# Cimientos deploy shape (C7=A)

**Class of hosting:** PaaS / container for `apps/api` (Dart Frog) + **managed PostgreSQL**.

Concrete vendor brands are deferred (C-D3). Required pieces:

1. Container image running `dart_frog` / compiled API on an HTTP port.
2. Managed Postgres with SSL as required by the provider; app uses `MURU_PG_*` env vars. Production must set `MURU_PG_HOST`, `MURU_PG_DB`, `MURU_PG_USER`, and `MURU_PG_PASSWORD`; a missing or blank value fails instead of connecting with localhost or practice credentials. Local and test may omit those values only when `MURU_ENV` is `local` or `test`. Port may default to 5432.
3. Secrets for email + SMS/WhatsApp delivery providers (C-D2 deferred) injected at runtime.
4. Private household file store beside the API (ADR-0003 / REQ-DOC-005 / REQ-DOC-008). Set `MURU_OBJECT_STORE_DIR` to a writable directory. The first household file request fails if that variable is empty. Install `heif-convert` (`libheif-examples`) and, for HEVC HEIC, `libheif-plugin-libde265`. Back up Postgres, including `household_file_keys`, and back up the object-store directory. If the household key backup is lost, stored files cannot be opened.

5. API Postgres connections default to **SSL required** (`SslMode.require`); local tests may pass `SslMode.disable`.
