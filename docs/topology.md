# Conceptual Runtime Topology

> Aligned with **arc42 Section 07** · Conceptual topology only (no install or launch commands).

## Logical Nodes

| Node | Execution Context | Responsibilities & Isolation |
|---|---|---|
| **DPM Desktop Host** | Windows user-mode process | WebView2 UI shell, local loopback static asset server, Python domain services, background job threads, Win32 window controller. |
| **Isolated Chromium Trees (0..N)** | Independent child process trees | One unique `--user-data-dir` per launched profile under `<root>/profiles/<id>/`, isolating storage, cookies, proxy route, and staged extensions. |
| **Local NTFS Workspace** | Split into `<root>` (state) & `<assets_root>` (assets + `browser/`) | Containment-checked configs, profile trees, redacted JSONL logs, and staging directories. |
| **External HTTPS Boundary** | On-demand outbound TLS only | Restricted to allowlisted GitHub release/asset hosts (Chromium runtime) and Discord identity endpoint (token verification). |

## Workspace Modes

- **Development / Disposable**: Writable root strictly confined under a designated disposable parent (`allowed_parent`).
- **Product**: Writable root stamped with `.discord-profile-manager-product-root` and blocked from targeting protected live directories or unowned non-empty folders.
