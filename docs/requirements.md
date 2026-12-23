# Software Requirements Specification (SRS)

> Standard Alignment: **ISO/IEC/IEEE 29148:2018** · Pure Declarative Specification

## Purpose & Scope

**Discord Profile Manager (DPM)** is a single-user Windows desktop system for managing isolated Chromium browser profiles across multiple Discord accounts concurrently.

- **In Scope**: Profile lifecycle, folder/label grouping, deterministic environment presets, unauthenticated proxy routing & reachability checks, staged MV3 extensions, transient token/account workflows, self-managed Ungoogled Chromium runtime lifecycle, Win32 window tiling, and redacted JSONL telemetry.
- **Out of Scope**: Cloud sync, remote multi-user servers, centralized credential vaults, headless bot automation, and authenticated proxy tunneling.

## Actors

| Actor | Role |
|---|---|
| **Desktop Operator** | Local Windows user managing profiles, folders, environments, proxies, extensions, and runtime updates via the desktop UI. |
| **Isolated Chromium Instance** | Managed child browser process bound to a dedicated `--user-data-dir`. |
| **Upstream Chromium Release Service** | Allowlisted HTTPS release host supplying archives and SHA-256 digests. |
| **Discord Identity API** | Read-only HTTPS endpoint (`GET /users/@me`) verifying transient pasted user tokens. |

## Functional Requirements

- **Profile Catalog (`FR-01`)**: Versioned catalog (`v1`, max `9,999` profiles) with unique Windows-safe IDs, relative contained paths, UTC timestamps, contiguous `1..N` STT ordering, optimistic reorder (`base_revision`), and confirmed deletion gated on inactive Chromium state.
- **Folders / Labels (`FR-02`)**: Up to `50` metadata-only labels (`fld_<8-hex>`, `1..30` chars, `#RRGGBB`) guarded by an independent SHA-256 `folders_revision`.
- **Launching & Process Supervision (`FR-03`)**: Deterministic Chromium command assembly, `1.5s` startup grace verification, cancellable batch launch, single-pass OS process inspection, graceful `WM_CLOSE`, and Win32 grid tiling/restore.
- **Environment Policy (`FR-04`)**: Deterministic presets (`auto`, `desktop`, `windows_chromium`, `linux_chromium`, `android_chromium`, `custom`, `generated`, legacy `mobile`), decoupled from window geometry, with Windows-to-IANA timezone mapping.
- **Unauthenticated Proxy (`FR-05`)**: Endpoint-only `http`, `https`, `socks4`, `socks5` with strict host/port validation, rejecting embedded credentials, plus async reachability check.
- **Staged Extensions (`FR-06`)**: Read-only master registry, v2 global enablement policy (required vs optional), per-profile staging, and optional toolbar pinning with `Preferences` backup rotation (max `10`).
- **Accounts & Token Validation (`FR-07`)**: Transient input written only to profile-local Autofill `config.js` when stopped; local hygiene checks before bounded concurrent HTTPS verification (`5..16` workers, `64 KiB` cap, `30s` rate-limit cap), refusing bots and duplicate emails.
- **Browser Runtime (`FR-08`)**: Non-blocking first install (`PINNED_TAG`), HTTPS allowlist downloads, SHA-256 verification, safe staging extraction, active-process swap gate, and single-generation rollback (`browser.previous/`).
- **Session Telemetry (`FR-09`)**: Append-only JSONL session logs (max `30` retained) with strict key and pattern redaction across backend and frontend events.

## Business Rules & Security Invariants

| ID | Invariant |
|---|---|
| **BR-01** | Zero credentials allowed inside `config/profiles.json`. |
| **BR-02** | Mutating operations fail closed (`profile_running` / `chromium_running`) when target Chromium processes are active. |
| **BR-03** | All managed paths must resolve within declared roots with zero symlinks or NTFS reparse points. |
| **BR-04** | Malformed or unexpectedly missing catalog files are preserved intact and never silently repaired. |
| **BR-05** | Bridge DTOs strip sensitive key names automatically (exempting only `token_line_index`). |
| **BR-06** | Expected domain refusals return structured `{ok: false, error}` envelopes rather than unhandled exceptions. |

## Non-Functional Requirements

- **Atomicity (`NFR-01`)**: Temp-file write + `fsync` + re-validation + atomic replace with bounded retry on `WinError 5/32`.
- **Concurrency (`NFR-02`)**: Non-blocking cross-process OS file lock + in-process locks + optimistic byte/revision verification.
- **Responsiveness (`NFR-03`)**: Long-running jobs execute off the UI thread with pollable progress and cooperative cancel.
- **Privacy (`NFR-04`)**: Machine-readable JSONL logs guaranteed free of raw credentials and absolute user/workspace paths.
- **Platform (`NFR-05`)**: Windows 10/11 x64 primary target with deterministic UTC storage and Vietnamese/English UI support.
