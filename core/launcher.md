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
7. Target web URL (`https://discord.com/app`)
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

See sequence diagram: [`../diagrams/launch-flow.mmd`](../diagrams/launch-flow.mmd).
