# 06. Runtime View

> arc42 Section 06 · Mapped to ISO/IEC/IEEE 42010:2022

## 6.1 Application Startup & Non-Blocking Initialization

1. **Composition Root**: Resolves `<root>` (state) and `<assets_root>` (read-only assets), instantiates `SessionLogManager`, wires domain services into `RevampedComposition`, and constructs `ProductAPI`.
2. **Background Runtime Hook**: Triggers `BrowserRuntimeService.start_on_startup()` asynchronously (installing pinned Chromium if absent or checking for upstream updates if `auto_download` is enabled) so the desktop window opens immediately.
3. **Desktop Window & Native Constraints**: Launches the WebView2 shell over local loopback HTTP (`1600×900`, resizable). Once the `shown` event fires, a synchronized callback installs Win32 aspect-ratio/minimum-size constraints (`install_aspect_ratio_constraint`), cleanly unwound before `FormClosing` disposal.
4. **Frontend Startup Gate**: The React `StartupGate` waits for `pywebviewready`, invokes `initialize_catalog`, loads profiles, folders, preferences, runtime info, and about metadata, reporting bounded startup task warnings (`bridge`, `catalog`, `profiles`, `preferences`, `runtime`, `about`) to the session log.

## 6.2 Profile Launch Flow

See sequence diagram: [`../04-diagrams/profile-launch-sequence.mmd`](../04-diagrams/profile-launch-sequence.mmd).

1. **Pre-Flight Checks**: Verify `browser/chrome.exe` exists; acquire profile operation context; load profile record, directory, and table position.
2. **Extension Staging & Pinning**: `ExtensionService` validates master extension sources, stages required and enabled optional extensions into `<profile_dir>/Unpacked Extensions/`, and (if the profile is not running) backs up Chromium `Preferences` and pins eligible optional extensions by manifest-derived ID.
3. **Command Assembly**: `ChromiumLauncher.build_command` constructs the deterministic argument vector (`--user-data-dir`, fixed isolation switches, environment arguments, window placement geometry, optional `--proxy-server`, target URL, and `--disable-extensions-except` / `--load-extension`).
4. **Spawn & Startup Grace**: Spawns Chromium via injected `process_factory` redirecting stderr to a rotated per-launch log. Polls for `1.5s` (at `0.1s` intervals). If the process exits early, records a failure tail and returns a structured `chromium_launch_failed` refusal.
5. **Post-Launch Commit & Window Correction**: Updates `last_opened_at` in the catalog only after process survival is confirmed, and applies bounded Win32 post-launch window placement correction if configured.

## 6.3 Batch Token Validation & Import Flow

See sequence diagram: [`../04-diagrams/token-validation-and-import-sequence.mmd`](../04-diagrams/token-validation-and-import-sequence.mmd).

1. **Job Dispatch**: `ProductAPI.import_tokens_txt` enqueues an asynchronous `JobManager` task and immediately returns a `job_id`.
2. **Local Hygiene Filter**: Each line is trimmed and validated locally (length `20..200`, non-placeholder, printable ASCII, no whitespace) before any network call.
3. **Bounded Concurrent Verification**: A `ThreadPoolExecutor` (`default 5`, `max 16` workers) issues HTTPS `GET /users/@me` requests with desktop Chrome User-Agent matching the installed Chromium version, `10s` timeout, `64 KiB` body cap, and bounded `Retry-After` backoff (`max 30s`).
4. **Collision & Bot Refusal**: Responses flagged as bot accounts (`token_bot`) or matching an existing profile's email (`token_duplicate`) are recorded in the job report without mutating state.
5. **Isolated Persistence & Redacted Report**: Valid tokens create new profiles under `CatalogWriteCoordinator.mutation()`, writing the token exclusively to profile-local `config.js` and committing non-sensitive metadata to `profiles.json`. The job report is sanitized via `_json_safe` (exempting only `token_line_index`) so zero token values ever reach the UI or session logs.

## 6.4 Browser Runtime Install / Update / Rollback Flow

See state machine diagram: [`../04-diagrams/browser-runtime-state.mmd`](../04-diagrams/browser-runtime-state.mmd).

1. **Active Process Gate**: Refuses any swap or rollback if `_runtime_process_ids` detects any running process whose executable resolves inside `browser/`.
2. **Verified Download & Staging**: Fetches release metadata from `api.github.com`, validates HTTPS redirects against `DOWNLOAD_HOSTS`, downloads the Windows x64 zip (`<= 512 MiB`), verifies its SHA-256 digest, extracts plain files (`<= 2 GiB`, rejecting path traversal and symlinks) into `browser.staging/`, and confirms `chrome.exe` version metadata.
3. **Atomic Directory Swap**: Moves any pre-existing `browser.previous/` to `browser.older/`, moves `browser/` to `browser.previous/`, moves `browser.staging/` to `browser/`, and quietly prunes `browser.older/`. If a swap step fails mid-flight, executes compensating restoration and surfaces `RESTORE_FAILED_MESSAGE` if recovery cannot complete.
