# Core Architecture

> Declarative specification of the backend domain services layer.

The `core` subsystem is the authoritative heart of DPM. All services are dependency-injected through an explicit composition root (`RevampedComposition`), separating writable workspace state (`root`) from read-only repository assets (`assets_root`).

## Module Map

| Spec | Responsibility |
|---|---|
| [`bridge.md`](./bridge.md) | `ProductAPI` DTO facade, `_bridge_refusals` envelope, `_json_safe` stripping, and `JobManager` |
| [`profiles.md`](./profiles.md) | Profile CRUD, stable `1..N` STT ordering, optimistic reorder, and safe deletion |
| [`folders.md`](./folders.md) | Metadata-only folder/label definitions, bulk assignment, and independent SHA-256 revisions |
| [`storage.md`](./storage.md) | `CatalogWriteCoordinator`, `OperationLock`, atomic temp-file publish, and `MirrorCoordinator` |
| [`accounts.md`](./accounts.md) | Account parsing, profile-local Autofill staging, and Discord token validation, paced account sync and exports |
| [`account-index.md`](./account-index.md) | Finding a profile by UID, email, phone or token, without network |
| [`token-vault.md`](./token-vault.md) | The plain-text local copy of all tokens, grouped by label |
| [`extensions.md`](./extensions.md) | Read-only master discovery, staged deployment, v2 global policy, and toolbar pinning |
| [`runtime.md`](./runtime.md) | Self-managed Ungoogled Chromium install, update check, staging swap, and rollback |
| [`launcher.md`](./launcher.md) | Command assembly, startup grace polling, and single-pass OS process inspection |
| [`environment.md`](./environment.md) | Deterministic presets, Windows-to-IANA timezone mapping, and window size policies |
| [`proxy.md`](./proxy.md) | Unauthenticated proxy normalization, rejection rules, and async reachability checks |
| [`windows.md`](./windows.md) | Win32 grid tiling, pre-tile snapshots, graceful `WM_CLOSE`, and `WM_SIZING` aspect-ratio hook |
| [`telemetry.md`](./telemetry.md) | Redacted per-session JSONL logging and UTF-8 VT100 CLI logging |

## Workspace Composition Modes

- **Development / Disposable Mode**: State root is confined strictly beneath a designated disposable parent directory (`allowed_parent`). Product-mode credential workflows are refused.
- **Product Mode**: State root is stamped with an explicit ownership marker (`.discord-profile-manager-product-root`) and guarded against targeting protected live directories or unowned non-empty folders.
