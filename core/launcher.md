# Launcher & Process Supervision

Assembles deterministic Chromium command lines, supervises startup health, and inspects running OS processes in a single shared pass.

## Command Assembly (`ChromiumLauncher.build_command`)

Assembles switches deterministically without executing a shell:
1. Executable path (`browser/chrome.exe`)
2. Isolation root (`--user-data-dir=<profile_data_dir>`)
3. Fixed baseline flags (`--new-window`, `--no-first-run`, `--no-default-browser-check`, `--disable-sync`, `--process-per-site`)
4. Effective environment arguments from [`environment.md`](./environment.md)
5. Optional window placement geometry arguments
6. Optional `--proxy-server` flag from [`proxy.md`](./proxy.md)
7. Address of the Discord web application
8. Optional `--disable-extensions-except` and `--load-extension` for validated staged paths

## Startup Grace Verification

- Launches Chromium via injected `process_factory` redirecting stderr to a rotated per-launch log (`LAUNCH_LOG_KEEP = 20`).
- Polls exit state across a `1.5s` grace window (`0.1s` interval).
- Early exits trigger `ChromiumLaunchError` (`chromium_launch_failed`) carrying the exit code and a redacted stderr tail (`4096` bytes max).
- `last_opened_at` is committed to `profiles.json` **only** after the process survives the grace window.

## Single-Pass Process Inspection (`ChromiumProcessInspector`)

- Walks the OS process table **once** per refresh rather than once per profile row.
- Indexes target directories and all ancestor paths in memory for fast lookup.
- Matches `--user-data-dir` arguments against managed profile roots (exact or ancestor containment).
- On `AccessDenied` for sandboxed child processes, walks up to `10` parent Chromium processes; if still unreadable, fails closed with `ProfileManagerError` rather than falsely assuming the profile is closed.

### Status Polling

The table asks for every profile's status every 4 seconds, or every 2 seconds while a batch runs. For this display-only question the inspector remembers which folder each living process uses, because a command line cannot change while its process lives. It checks that the process ID was not given to a new process. If processes cannot be read at that moment, the poll is refused and the table keeps its last known values. After three failures in a row it shows `Error`.

Launching, deleting and changing a profile's account never use that memory. Renaming and environment or proxy settings do not need the answer: they are allowed while the browser is open. See [`../decisions/safe-status-caching.md`](../decisions/safe-status-caching.md).

## Batch Launch

A user opens 20 profiles. Started back to back, they all compete for the CPU and all load slowly. So the batch starts them one at a time and, before the next one, waits while the whole CPU is above 80%.

- The wait checks every 0.4 seconds and lasts at most 6 seconds per profile, so a machine that is always busy still finishes the batch.
- Cancelling ends the wait at once.
- If the CPU load cannot be read, the batch continues.
- The user's own delay (0 to 60 seconds) comes first, then the CPU wait.
- One profile that fails to start is reported, and the batch goes on.

See sequence diagram: [`../diagrams/launch-flow.mmd`](../diagrams/launch-flow.mmd).
