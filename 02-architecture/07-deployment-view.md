# 07. Deployment View (Conceptual Topology Only)

> arc42 Section 07 · Mapped to ISO/IEC/IEEE 42010:2022
> **PURE-ARCHITECTURE Notice**: This section describes the **conceptual runtime topology and isolation boundaries only**. No installation procedures, launch commands, or operational runbooks are included.

## 7.1 Conceptual Node Topology

DPM operates as a **single-node, local-first Windows desktop topology** with zero server-side backend infrastructure owned by the application:

| Logical Node | Execution Context | Responsibilities & Isolation |
|---|---|---|
| **DPM Desktop Host Process** | Windows user-mode process (single instance recommended, cross-process lock protected) | Hosts the embedded WebView2 presentation shell, local loopback static asset server, Python domain services, background job worker threads, and Win32 window controller. |
| **Isolated Chromium Process Trees (0..N)** | Independent Windows child process trees per launched profile | Each tree is bound to a unique `--user-data-dir` under `<root>/profiles/<id>/`, isolating cookies, storage, cache, proxy routing, and staged unpacked extensions from all other profiles. |
| **Local Workspace Storage Volume** | Local NTFS directory hierarchy split into `<root>` (writable state) and `<assets_root>` (read-only master assets + self-managed `browser/` slot) | Enforces path containment and zero reparse-point traversal across configuration catalogs, profile data trees, diagnostic JSONL logs, and staging directories. |
| **External HTTPS Boundary (Optional / On-Demand)** | Outbound TLS connections only | Restricted to two read-only external boundaries: (1) allowlisted GitHub release/asset hosts for Ungoogled Chromium runtime lifecycle, and (2) Discord identity endpoint for explicit user-token verification. |

## 7.2 Workspace Mode Topology

DPM distinguishes two explicit workspace modes at composition time:
- **Development / Disposable Mode**: State root is strictly constrained beneath a designated disposable parent directory (`allowed_parent`); product-mode credential flows are rejected unless explicitly composed.
- **Product Mode**: State root is initialized with an ownership marker (`.discord-profile-manager-product-root`) and guarded against targeting protected live roots or non-empty unowned directories.
