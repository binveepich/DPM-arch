# Software Requirements Specification (SRS) — Discord Profile Manager (DPM)

> Standard Alignment: **ISO/IEC/IEEE 29148:2018**
> Track: `PURE-ARCHITECTURE` (Declarative Specification Only)

---

## 1. Purpose and Scope

**Discord Profile Manager (DPM)** is a single-user Windows desktop system designed to create, organize, configure, launch, monitor, and maintain isolated Chromium browser profiles for managing multiple Discord accounts concurrently.

### 1.1 System Boundaries
- **In Scope**:
  - Isolated per-profile browser user-data directory lifecycle (create, rename, reorder, classify, launch, close, delete).
  - Deterministic Chromium runtime environment configuration (platform presets, locale/timezone mapping, viewport/window placement).
  - Unauthenticated per-profile network proxy configuration and reachability verification.
  - Staged deployment and toolbar-pinning policy for bundled unpacked Chromium extensions.
  - Transient Discord user-token validation and batch account/token import workflows.
  - Self-managed Ungoogled Chromium runtime lifecycle (pinned initial install, upstream update check, staged update, single-generation rollback).
  - Redacted per-session diagnostic telemetry.
- **Out of Scope**:
  - Cloud synchronization, multi-user remote servers, or centralized credential vaults.
  - Automated Discord client protocol bots or headless API automation beyond single-endpoint token validation.
  - Authenticated proxy tunneling (proxy username/password persistence is explicitly forbidden by policy).

---

## 2. Stakeholders and Actors

| Actor | Role | Primary Interactions |
|---|---|---|
| **Desktop Operator** | Primary local human user on Windows | Manages profiles, folders, proxies, environments, extensions, browser runtime updates, and window tiling through the desktop UI. |
| **Isolated Chromium Instance** | Managed child OS process per profile | Runs Discord Web inside a dedicated `--user-data-dir` with assigned environment flags, proxy switch, and staged unpacked extensions. |
| **Upstream Chromium Release Service** | External HTTPS release host (allowlisted) | Supplies release metadata, Windows x64 archive assets, and SHA-256 checksums for the browser runtime manager. |
| **Discord Identity API** | External HTTPS identity endpoint | Validates pasted user tokens via read-only user identity lookup (`GET /users/@me`) without storing tokens in application catalogs. |

---

## 3. Functional Requirements

### FR-01: Profile Catalog & Lifecycle Management
- **FR-01.1**: The system shall maintain an application-owned versioned profile catalog (`version = 1`) supporting up to `9,999` displayed profiles.
- **FR-01.2**: Each profile shall have a unique, Windows-safe `profile_id` (canonical pattern `profile_NNNN` for newly created profiles), a non-empty `display_name`, a relative `profile_directory` strictly contained under `profiles/` or `data/`, an ISO-8601 UTC `created_at` timestamp, an optional `last_opened_at` timestamp, and a stable 1-based display sequence number (`stt`).
- **FR-01.3**: Deleting one or more profiles shall require explicit confirmation, refuse deletion if any target profile's Chromium process is active, and compact remaining `stt` values contiguously (`1..N`).
- **FR-01.4**: Reordering profiles shall require an optimistic concurrency `base_revision` token obtained prior to reordering; stale revisions shall be refused without mutating the catalog.

### FR-02: Folder / Label Classification
- **FR-02.1**: The system shall support up to `50` metadata-only organizational folders/labels, each with a stable identifier (`fld_<8-hex>`), normalized name (`1..30` characters), hex color (`#RRGGBB`), and display order.
- **FR-02.2**: Folder definitions and profile-to-folder assignments shall use a dedicated SHA-256 `folders_revision` independent of `stt`, `last_opened_at`, account, or proxy updates, so concurrent label edits and profile reorders do not invalidate each other.
- **FR-02.3**: Deleting a folder shall require confirmation and unassign affected profiles without deleting profile data.

### FR-03: Isolated Browser Launching & Process Supervision
- **FR-03.1**: Launching a profile shall assemble a deterministic Chromium command line targeting the profile's isolated `--user-data-dir`, fixed isolation flags, effective environment flags, optional proxy switch, window placement coordinates, and enabled staged extensions.
- **FR-03.2**: A launch shall observe a bounded startup grace window (`1.5s`, polled at `0.1s`) to detect immediate crash exits and surface structured launch failure errors rather than falsely reporting a running profile.
- **FR-03.3**: The system shall support batch launching of multiple profiles as a cancellable asynchronous job with configurable inter-launch delay.
- **FR-03.4**: Status refreshes shall inspect active OS Chromium processes in a single shared pass, matching process command-line `--user-data-dir` arguments against managed profile roots (with parent-process fallback on access-denied child processes).
- **FR-03.5**: The system shall support graceful closing of open profile Chromium windows (`WM_CLOSE`) and automated grid tiling / pre-tile restoration of DPM-owned Chromium windows on the primary monitor work area.

### FR-04: Runtime Environment Policy
- **FR-04.1**: Each profile shall support deterministic runtime environment presets (`auto`, `desktop`, `windows_chromium`, `linux_chromium`, `android_chromium`, `custom`, `generated`, plus legacy `mobile` compatibility).
- **FR-04.2**: Platform identity (e.g., Android user-agent/touch metadata) shall remain decoupled from desktop window geometry unless legacy compatibility applies.
- **FR-04.3**: Windows system time zone identifiers shall map deterministically to canonical IANA time zone identifiers.

### FR-05: Unauthenticated Proxy Policy
- **FR-05.1**: Profiles shall optionally enable an unauthenticated proxy supporting schemes `http`, `https`, `socks4`, and `socks5` with validated hostname/IPv4/IPv6 literal and TCP port (`1..65535`).
- **FR-05.2**: Proxy strings containing authentication credentials (`user:pass@host`) or legacy credential fields (`proxy_username`, `proxy_password`) shall be rejected or stripped on load and never persisted.
- **FR-05.3**: The system shall provide an asynchronous proxy reachability check job with bounded timeout.

### FR-06: Staged Browser Extensions
- **FR-06.1**: Master extension sources shall be treated as read-only inputs and staged per profile into `<profile_dir>/Unpacked Extensions/`.
- **FR-06.2**: Extension enablement shall be governed by a versioned global policy (`version = 2`) distinguishing required built-in extensions (always enabled, e.g., `discord-autofill-extension`) from optional opt-in extensions (`discord-token-extractor-extension`, `discord-uid-scraper-extension`).
- **FR-06.3**: Optional enabled extensions with a stable manifest `key` shall be eligible for automated toolbar pinning in Chromium `Preferences`, backed up prior to modification (retaining up to `10` timestamped backup batches). Required extensions shall not be auto-pinned.

### FR-07: Account Compatibility & Token Validation
- **FR-07.1**: Account credentials (`email:password[:totp]`) and pasted Discord user tokens shall be accepted only as transient input to write profile-local Autofill configuration (`config.js`), refusing any write while the target profile's Chromium instance is running.
- **FR-07.2**: Single and batch token validation shall perform local format hygiene checks (rejecting placeholders, whitespace, control characters, and out-of-range lengths `20..200`) before contacting the Discord identity endpoint over HTTPS with bounded concurrency (`default 5`, `max 16`), bounded response size (`64 KiB`), and bounded rate-limit backoff (`max 30s`).
- **FR-07.3**: Bot accounts and duplicate email collisions against existing profiles shall be refused with stable machine-readable error codes (`token_invalid`, `token_bot`, `token_duplicate`, `token_error`) before mutating any profile or catalog.

### FR-08: Self-Managed Browser Runtime Lifecycle
- **FR-08.1**: On first run (when auto-download is enabled), the system shall install a pinned Ungoogled Chromium release into `browser/` in the background without blocking the desktop UI window.
- **FR-08.2**: Archive downloads shall enforce HTTPS-only requests restricted to an explicit GitHub host allowlist, bounded response/archive/extraction sizes (`2 MiB` API, `512 MiB` zip, `2 GiB` extracted), SHA-256 digest verification, zip-slip/symlink rejection, and binary version confirmation in `browser.staging/` prior to swap.
- **FR-08.3**: Updates and rollbacks shall refuse execution if any OS process is running from `browser/`. Updates shall preserve the immediately preceding build in `browser.previous/` for one-step rollback and never modify `profiles/`, `config/`, `extensions/`, or `logs/`.

### FR-09: Diagnostic Session Logging
- **FR-09.1**: Each application run shall write structured, append-only JSONL telemetry events under `logs/sessions/` with bounded retention (`max 30` sessions).
- **FR-09.2**: All logged payloads (backend and frontend) shall pass through strict key-based and pattern-based redaction for tokens, passwords, TOTP secrets, proxy credentials, emails, and user home/workspace absolute paths.

---

## 4. Business Rules & Security Invariants

| ID | Rule / Invariant | Enforcement Point |
|---|---|---|
| **BR-01** | **Zero Credentials in Application Catalog**: `profiles.json` must never contain keys matching `password`, `token`, `totp`, `cookie`, `session`, `credential`, `secret`, `proxy_username`, or `proxy_password`. | Schema validation before every catalog read/write. |
| **BR-02** | **No Mutation While Profile Active**: Account/token updates, profile deletions, and browser runtime swaps must fail closed (`profile_running` / `chromium_running`) when target Chromium processes are active. | Pre-write process inspection gate. |
| **BR-03** | **Path Containment & No Reparse Points**: Every managed filesystem path must resolve inside its declared root and contain zero symlinks or Windows NTFS junctions/reparse points. | Centralized `checked_path` & tree-walk validators. |
| **BR-04** | **No Silent Data Repair**: Malformed or unexpectedly missing catalog/legacy state files must be left untouched on disk and surfaced as explicit errors. | Storage load boundary. |
| **BR-05** | **DTO Secret Stripping**: All values crossing the desktop bridge must be JSON-safe and automatically stripped of sensitive key names (except explicitly allowlisted positional metadata such as `token_line_index`). | Bridge serialization layer. |
| **BR-06** | **Expected Refusals as Data**: Domain refusals (`ProfileManagerError` subclasses) cross the desktop bridge as structured `{ok: false, error: {code, message, profile}}` payloads rather than unhandled exceptions. | Bridge refusal decorator. |

---

## 5. Non-Functional Requirements (NFRs)

- **NFR-01 (Data Integrity & Atomicity)**: All JSON persistence stores (`profiles.json`, `folders.json`, `extensions.json`, `browser_runtime.json`, `Local State`) must write to a same-directory temporary file, flush and `fsync`, re-validate, and atomically replace the target with bounded retry on transient Windows sharing locks (`WinError 5/32`).
- **NFR-02 (Concurrency Safety)**: Cross-process mutations must be serialized by a non-blocking OS file lock (`msvcrt.locking` / `fcntl.flock`), paired with in-process re-entrant mutation/write locks and optimistic byte-comparison checks.
- **NFR-03 (UI Responsiveness)**: Long-running operations (batch launch, batch account/token import, proxy check, browser download/update/rollback) must execute asynchronously off the UI thread and expose pollable job state with cooperative cancellation.
- **NFR-04 (Observability & Privacy)**: Diagnostic logs must remain machine-readable (JSONL) for post-mortem analysis while guaranteeing zero secret or raw PII leakage.
- **NFR-05 (Platform Compatibility)**: Primary target is Windows 10/11 x64 (WebView2 + Win32 window management + NTFS reparse-point checks), with deterministic UTC timestamp handling and Vietnamese/English UI localization support.
