# 03. Context and Scope

> arc42 Section 03 · Mapped to ISO/IEC/IEEE 42010:2022

See visual context diagram: [`../04-diagrams/system-context.mmd`](../04-diagrams/system-context.mmd).

## 3.1 Business Context

| External Neighbor | Direction | Data / Interaction |
|---|---|---|
| **Desktop Operator** | Bidirectional | Interacts with the desktop UI to manage profiles, folders, environment presets, proxies, extension policies, window tiling, batch imports, and Chromium runtime updates. |
| **Isolated Chromium Instances** | Outbound (spawn/control) & Inbound (OS inspection) | DPM spawns isolated browser processes per profile with deterministic flags and staged extensions, inspects active OS process command lines, posts `WM_CLOSE`, and adjusts Win32 window geometry. |
| **Upstream Chromium Release Service** | Outbound HTTPS (Read-Only) | DPM queries release metadata and downloads Windows x64 Ungoogled Chromium archives + SHA-256 digests from an explicit GitHub host allowlist. |
| **Discord Identity API** | Outbound HTTPS (Read-Only) | DPM sends single-endpoint identity verification requests (`GET /users/@me`) with transient user tokens during explicit token validation or batch token import. |
| **Optional User Proxy Endpoint** | Outbound (TCP/HTTP/SOCKS) | Checked asynchronously for reachability during proxy testing and passed to Chromium via `--proxy-server` at profile launch. |

## 3.2 Technical Context

| Boundary | Transport / Mechanism | Trust & Safety Controls |
|---|---|---|
| **UI Shell ↔ Backend Core** | In-process desktop bridge (`window.pywebview.api` ↔ `ProductAPI`) | JSON-safe DTO serialization, automatic sensitive-key stripping, structured `{ok: false, error}` refusal envelopes, no direct filesystem/process primitives exposed to UI. |
| **Backend Core ↔ Local Filesystem** | OS filesystem + `msvcrt`/`fcntl` file locks | `checked_path` containment, symlink/NTFS reparse-point rejection, temp-file + `fsync` + atomic replace, optimistic byte comparison. |
| **Backend Core ↔ OS Processes & Win32** | Process table inspection (`psutil`) + `user32`/`dwmapi` | Single-pass `--user-data-dir` matching, PID-owned `Chrome_WidgetWin_*` HWND filtering, pre-tile `WINDOWPLACEMENT` snapshots. |
| **Backend Core ↔ External HTTPS Hosts** | Standard library TLS/HTTP client | Strict HTTPS enforcement, redirect host allowlist (`_SafeRedirectHandler`), response size caps, fixed timeouts, and error-code normalization (discarding raw exception text). |
