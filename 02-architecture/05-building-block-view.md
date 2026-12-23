# 05. Building Block View

> arc42 Section 05 · Mapped to ISO/IEC/IEEE 42010:2022

See component diagram: [`../04-diagrams/container-components.mmd`](../04-diagrams/container-components.mmd).

## 5.1 Level 1 — System Decomposition

DPM is structured into five strictly layered subsystems inside a single desktop process, supervising external Chromium child processes:

1. **Desktop Presentation Shell (`frontend/`)**: React + Tailwind SPA rendered inside a native WebView2 window. Communicates exclusively via `bridge.js` (`window.pywebview.api`). Manages view state, startup splash gate, profile table, dialogs, theme/motion preferences, and error presentation.
2. **Product API Facade & Job Coordinator (`ProductAPI` + `JobManager`)**: Translates UI bridge calls into domain service invocations, wraps expected domain refusals into `{ok: false, error}` envelopes, enforces `_json_safe` sensitive-key stripping, and orchestrates background threads for long-running jobs.
3. **Domain Services Layer (`revamped/`)**: Stateless/injected service objects encapsulating all business rules:
   - `ProfileService`: Profile CRUD, STT ordering (`1..N`), optimistic reorder, safe deletion.
   - `FolderService`: Metadata-only folder/label CRUD, bulk profile assignment, SHA-256 revision checks, and backup rotation.
   - `AccountCompatibilityService` & `token_login`: Account parsing (`email:password[:totp]`), profile-local Autofill `config.js` staging, and Discord `/users/@me` token validation.
   - `ExtensionService`: Read-only master extension discovery, staged per-profile deployment, global policy (`extensions.json` v2), and safe Chromium `Preferences` toolbar pinning.
   - `EnvironmentPolicy` & `ProxyPolicy`: Deterministic Chromium runtime flags, Windows-to-IANA timezone mapping, and unauthenticated proxy normalization/validation.
   - `ChromiumLauncher`, `ChromiumProcessInspector`, `WindowPlacement`: Command assembly, startup grace verification, single-pass OS process inspection, graceful window close, and Win32 grid tiling/restoration.
   - `BrowserRuntimeService`: Self-managed Ungoogled Chromium install, update check, staged swap, and rollback.
4. **Persistence & Safety Primitives (`core`, `models`, `storage`, `session_log`)**:
   - `ProjectPaths`: Separates writable workspace state (`root`) from read-only repository assets (`assets_root`).
   - `checked_path` & `ensure_tree_has_no_links`: Containment and reparse-point security boundary.
   - `ProfileCatalogStore`, `FolderStore`, `ExtensionPolicyStore`, `LegacyStateStore`, `MirrorCoordinator`, `CatalogWriteCoordinator`, `OperationLock`.
   - `SessionLogManager`: Redacted per-session JSONL telemetry writer.
5. **Bundled Browser Extensions (`extensions/`)**:
   - `discord-autofill-extension` (Required, MV3): Content scripts (`config.js`, `totp.js`, `content.js`) automating login/2FA/token injection on Discord Web.
   - `discord-token-extractor-extension` (Optional, MV3): On-demand active-tab script extracting session token to clipboard.
   - `discord-uid-scraper-extension` (Optional, MV3): On-demand active-tab script extracting public Discord UID to clipboard.

## 5.2 Level 2 — Storage & Asset Boundary Separation

| Category | Logical Root | Mutability | Owned By |
|---|---|---|---|
| **Application Configs** | `<root>/config/` | Read-Write (Atomic JSON) | `ProfileCatalogStore`, `FolderStore`, `ExtensionPolicyStore`, `BrowserRuntimeService`, UI Preferences |
| **Isolated Profile Trees** | `<root>/profiles/<id>/` | Read-Write (Per-Profile) | Chromium `--user-data-dir`, `ExtensionService`, `AccountCompatibilityService` |
| **Legacy Compatibility Root** | `<root>/data/` | Read-Write (Optional Mirror) | `LegacyStateStore`, `MirrorCoordinator` |
| **Diagnostic Telemetry** | `<root>/logs/sessions/` | Append-Only JSONL (Max 30) | `SessionLogManager` |
| **Managed Browser Runtime** | `<assets_root>/browser/` | Atomic Folder Swap | `BrowserRuntimeService` (siblings: `browser.staging`, `browser.previous`, `browser.older`, `browser.rollback`) |
| **Master Extension Sources** | `<assets_root>/extensions/` | Strictly Read-Only | Bundled distribution assets |
