# ADR-0003: Household object storage for documents (MUR-22)

**Status:** Accepted  

**Date:** 2026-12-22

## Context and problem statement

Today household photos, labs, and documents stay on the phone or in that browser (FC-2=B). Metadata may sync; file bytes do not. ROADMAP Pending #9 / MUR-22 locks durable server storage so the same files appear on the caregiver app and household web. Architecture forbids object storage until an ADR is accepted. This ADR is that gate. The owner accepted this ADR on 2026-12-22. Product implementation may proceed under this ADR.

## Decision drivers

- Locked explore `task_object-storage.md`: OS-FRAMING=A, OS-1…OS-12, OS-FC-1…OS-FC-15.
- Caregiver app and household web must see the same household files.
- Relay / phone-to-phone store was rejected as fragile.
- Stack stays Flutter/Dart + Drift + Dart Frog + Postgres. No JavaScript product runtime.
- Vendor brand for the file store is deferred, same as the API host (C-D3).
- Admin operators must not view or download household files.

## Considered options

1. **Private object/file store beside the API** – encrypted household files in a store next to Dart Frog; Postgres keeps metadata, keys, and catalog numbers only. Clients upload and download over HTTPS with a household session.
2. **Store file bytes as Postgres blobs** – keeps one database, but mixes large binaries with records, complicates backup and delete, and was rejected in OS-8=A.
3. **Keep bytes only on device / browser, or relay device to device** – current FC-2=B / D3-4=A behaviour; does not meet cross-device visibility. Relay was rejected as fragile.

## Decision outcome

**Chosen option:** 1. Private object/file store beside the API.

Locked rules this ADR records:

1. **Store class:** object/file store beside the Dart Frog API. Not Postgres blobs. Concrete vendor brand is chosen later, with the API host.
2. **Access:** HTTPS only. The store is not public. No public links. Only a signed-in household member of that household may upload, download, or delete. Any member may do this on an active pet; an archived pet is view-only until restored. A missing household identifier is a deny. A removed member loses upload/download/export. A new member sees existing household files. AdminUser cannot view or download household files; admin only edits catalog numbers.
3. **Bytes vs sync:** LocalDocument metadata stays LWW revision sync. File bytes travel through authenticated upload/download, not through pull/push. First successful store of the same DocumentId wins; a later upload of that id does not duplicate.
4. **Encryption:** before store, Müru encrypts each file with an automatic household key (`HouseholdFileKey`). The caregiver never types it. Someone who obtains only the file store sees unreadable data. The Müru server may decrypt for a signed-in member of that household so app, web, and ZIP still work. Database backup includes the household key. No unencrypted spare copy of household files. If the key is lost and there is no backup, server files cannot be opened. Removing a member does not rotate the household key in this change.
5. **Delete:** confirmed delete removes the object from the store and from household lists. No Müru trash. Vendor internal backups are not a Müru trash. Phone copies already on a device may remain until that device syncs the delete; Müru does not wipe another person’s device.
6. **Caps (per plan, admin-editable):** max file size default 10 × 1024 × 1024 bytes; upload pace default 20 files / 10 minutes per person. No household total-byte quota and no file-count quota. The old per-device `maxLocalDocumentBytes` no longer limits household files. A new file over the cap is rejected with a clear notice; no silent crop or compress. If admin lowers the cap, already stored larger files stay openable. After a person exceeds the pace, that person waits until their 10-minute window is back under the plan pace.
7. **Types:** upload PDF, JPG, PNG, and iPhone HEIC. HEIC is converted and stored as JPG; the original HEIC is not kept. The size cap applies to the stored file: if a HEIC is over the cap but the JPG fits, upload the JPG; if the JPG still exceeds the cap, reject as oversize. If conversion fails, show a notice, upload nothing, and leave no half file. Other types are rejected with a clear notice.
8. **Clients:** the caregiver app may keep a local copy for offline open. Household web always downloads on open and does not keep a durable browser copy. Phone may add or delete offline; those mutations stay pending. The first time a device is online after this change, it uploads leftover local files it still has. Web add/delete/replace need internet. App and web show that files are encrypted.
9. **ZIP:** export is available on the app and household web. It decrypts for the signed-in member and packs readable PDFs/photos, with the existing share caution. On the phone without internet, ZIP uses what that phone has and warns if some files are missing. Copy must say household files live in Müru and show on every device; phone backup is extra.

This ADR is Accepted. Implementation may proceed under this ADR and the locked session plan. Object storage without this ADR remains forbidden. Vendor wiring stays behind a store port; tests may use a fake store. Vendor brand stays deferred.

### Positive consequences

- Household files can appear on every signed-in device without a fragile relay.
- Postgres stays the records database; large binaries live in the file store.
- Encryption and session checks keep a stolen store dump unreadable and block cross-household reads.
- Vendor choice can wait, matching API hosting.

### Negative consequences

- The product now depends on a file store plus Postgres; both must be backed up, and the key backup is required to reopen files after restore.
- Server-side decrypt means the API can read household files for a signed-in member; this is intentional so web, app, and ZIP work, and admin is still barred from reading files.
- Offline phone copies and a removed member’s leftover phone files are outside server wipe.

## More information

- Explore session: `.agenticguild/active_sessions/task_object-storage.md`
- ROADMAP Pending #9 / MUR-22
- Architecture kill-list: object storage forbidden without ROADMAP/ADR (`docs/core/SYSTEM_ARCHITECTURE.md`)
- Prior ADRs: `0001-cimientos-stack.md`, `0002-caregiver-password-auth.md`
- Owner accepted this ADR on 2026-12-22 (Acepto = ACCEPT ADR). Implementation follows the locked session plan.
