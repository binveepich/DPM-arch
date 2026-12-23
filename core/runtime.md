# Browser Runtime Service

Independently installs, checks, updates, and rolls back the Ungoogled Chromium Windows x64 runtime inside `browser/` without touching `profiles/`, `config/`, `extensions/`, or `logs/`.

## Slot Topology

| Sibling Folder | Role |
|---|---|
| `browser/` | Active Ungoogled Chromium build with `dpm-runtime.json` marker |
| `browser.staging/` | Transient extraction and version-verification sandbox |
| `browser.previous/` | Single-generation rollback slot preserving the displaced build |
| `browser.older/` | Transient slot during update rotation (pruned after swap) |
| `browser.rollback/` | Transient scratch name used during rollback directory swap |

## Supply-Chain & Archive Guardrails

- **HTTPS Host Allowlist**: `_SafeRedirectHandler` restricts API calls to `api.github.com` and archive downloads/redirects to `github.com`, `objects.githubusercontent.com`, and `release-assets.githubusercontent.com`.
- **Bounded Sizes**: `2 MiB` max API JSON, `512 MiB` max zip archive, `2 GiB` max extracted payload.
- **Cryptographic Integrity**: Verifies the published SHA-256 digest before extracting.
- **Safe Extraction**: Rejects zip-slip traversal paths and symlinks; extracts plain files only; confirms `chrome.exe` version inside `browser.staging/` before promotion.
- **First Install vs Update**: First install uses `PINNED_TAG` (tested baseline); user-triggered updates target `latest` upstream release. Auto-download/check runs in the background on startup and can be toggled via `config/browser_runtime.json` (`auto_download`).

## Process Gate & Recovery

- `_runtime_process_ids` scans OS processes and refuses any swap/rollback if an executable inside `browser/` is running.
- Swap failures trigger compensating rollback; unrecoverable mid-swap states surface explicit manual recovery guidance (`RESTORE_FAILED_MESSAGE`).

See state machine: [`../diagrams/runtime-lifecycle.mmd`](../diagrams/runtime-lifecycle.mmd).
