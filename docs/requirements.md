# Software Requirements Specification (SRS)

> Standard Alignment: **ISO/IEC/IEEE 29148:2018** · Pure Declarative Specification

## Purpose & Scope

**Discord Profile Manager (DPM)** is a single-user Windows desktop system for managing isolated Chromium browser profiles across multiple Discord accounts concurrently.

- **In Scope**: Profile lifecycle, folder/label grouping, deterministic environment presets, unauthenticated proxy routing & reachability checks, staged MV3 extensions, token/account workflows, offline account search, paced Discord account sync, an optional plain-text local token vault, self-managed Ungoogled Chromium runtime lifecycle, Win32 window tiling, and redacted JSONL telemetry.
- **Out of Scope**: Cloud sync, remote multi-user servers, encrypted credential storage, headless bot automation, and authenticated proxy tunneling.

## Actors

| Actor | Role |
|---|---|
| **Desktop Operator** | Local Windows user managing profiles, folders, environments, proxies, extensions, and runtime updates via the desktop UI. |
| **Isolated Chromium Instance** | Managed child browser process bound to a dedicated `--user-data-dir`. |
| **Upstream Chromium Release Service** | Allowlisted HTTPS release host supplying archives and SHA-256 digests. |
| **Discord Identity API** | Read-only HTTPS endpoint that confirms pasted tokens and, on request, supplies account details for existing profiles. |

## Functional Requirements

- **Profile Catalog (`FR-01`)**: Versioned catalog (`v1`, max `9,999` profiles) with unique Windows-safe IDs, relative contained paths, UTC timestamps, contiguous `1..N` STT ordering, optimistic reorder (`base_revision`), and confirmed deletion that never removes the folder of a browser that is still open.
- **Folders / Labels (`FR-02`)**: Up to `50` metadata-only labels (`fld_<8-hex>`, `1..30` chars, `#RRGGBB`) guarded by an independent SHA-256 `folders_revision`.
- **Launching & Process Supervision (`FR-03`)**: Deterministic Chromium command assembly, `1.5s` startup grace verification, cancellable batch launch, single-pass OS process inspection, graceful `WM_CLOSE`, and Win32 grid tiling/restore.
- **Environment Policy (`FR-04`)**: Deterministic presets (`auto`, `desktop`, `windows_chromium`, `linux_chromium`, `android_chromium`, `custom`, `generated`, legacy `mobile`), decoupled from window geometry, with Windows-to-IANA timezone mapping.
- **Unauthenticated Proxy (`FR-05`)**: Endpoint-only `http`, `https`, `socks4`, `socks5` with strict host/port validation, rejecting embedded credentials, plus async reachability check.
- **Staged Extensions (`FR-06`)**: Read-only master registry, v2 global enablement policy (required vs optional), per-profile staging, and optional toolbar pinning with `Preferences` backup rotation (max `10`).
- **Accounts & Token Validation (`FR-07`)**: Transient input written only to profile-local Autofill `config.js` when stopped; local hygiene checks before bounded concurrent HTTPS verification (`5..16` workers, `64 KiB` cap, `30s` rate-limit cap), refusing bots and duplicate emails.
- **Account Search (`FR-10`)**: Finds profiles by UID, email, username, display name, phone, token or part of a token, without network; answers contain profile IDs and reasons, never tokens.
- **Account Sync (`FR-11`)**: Cancellable job, one profile at a time, `1.2s` apart by default (`0.2..15`), through the profile's HTTP/HTTPS proxy; refuses SOCKS instead of going direct; keeps "expired" apart from "could not check".
- **Local Token Vault (`FR-12`)**: Plain-text copy of all tokens, complete and per label; absent until a vault, scan or sync action creates it, then refreshed after most profile and label changes; never holds passwords or 2FA secrets.
- **Browser Runtime (`FR-08`)**: Non-blocking first install (`PINNED_TAG`), HTTPS allowlist downloads, SHA-256 verification, safe staging extraction, active-process swap gate, and single-generation rollback (`browser.previous/`).
- **Session Telemetry (`FR-09`)**: Append-only JSONL session logs (max `30` retained) with strict key and pattern redaction across backend and frontend events.

## Business Rules & Security Invariants

| ID | Invariant |
|---|---|
| **BR-01** | Zero credentials allowed inside `config/profiles.json`. |
| **BR-02** | Changing a profile's login or token is refused with `profile_running` while its browser is open. A confirmed delete first closes a browser that this run of the app started; if one is still open after that, the profile is not deleted and is reported with `profile_running`. Replacing the browser runtime runs as a job, which fails with a message while Chromium from `browser/` is running. `chromium_running` means a browser is using the shared folder that holds all profiles. Renaming, labels, table order, and environment or proxy settings are allowed while the profile's browser is open. |
| **BR-03** | All managed paths must resolve within declared roots with zero symlinks or NTFS reparse points. |
| **BR-04** | Malformed or unexpectedly missing catalog files are preserved intact and never silently repaired. |
| **BR-05** | Bridge DTOs strip sensitive key names automatically (exempting only `token_line_index`). Export operations are the one deliberate exception. |
| **BR-06** | Expected domain refusals return structured `{ok: false, error}` envelopes rather than unhandled exceptions. |
| **BR-07** | Account sync never replaces a profile's proxy with the direct connection. (Checking a pasted token does not use the proxy; see RISK-07.) |
| **BR-08** | Cached process results are for display only; before a launch, a delete or an account change, the processes are read again. |

## Non-Functional Requirements

- **Atomicity (`NFR-01`)**: Temp-file write + `fsync` + re-validation + atomic replace with bounded retry on `WinError 5/32`.
- **Concurrency (`NFR-02`)**: Non-blocking cross-process OS file lock + in-process locks + optimistic byte/revision verification.
- **Responsiveness (`NFR-03`)**: Long-running jobs execute off the UI thread with pollable progress and cooperative cancel.
- **Privacy (`NFR-04`)**: Machine-readable JSONL logs guaranteed free of raw credentials and absolute user/workspace paths.
- **Platform (`NFR-05`)**: Windows 10/11 x64 primary target with deterministic UTC storage and Vietnamese/English UI support.
