---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Desktop & Systems Engineering
  informed: Independent Re-Implementers
---

# Desktop Shell and Authoritative DTO Bridge

## Context and Problem Statement

DPM evolved from a legacy Tkinter desktop interface into a high-density management UI supporting up to `9,999` profiles, drag-and-drop ordering, folder popovers, batch progress banners, dark/light transitions, and Vietnamese localization. The UI needed modern responsiveness while keeping OS process supervision, filesystem containment, and secret redaction strictly inside a single authoritative backend.

## Decision Drivers

- Avoid bundling a second full Chromium runtime solely for the management UI.
- Keep zero direct filesystem, registry, or OS process privileges in frontend code.
- Return expected domain refusals as structured data rather than unhandled bridge tracebacks.
- Serve ES-module bundles reliably inside Microsoft Edge WebView2.

## Considered Options

1. **WebView2 (`pywebview`) + React SPA over Local Loopback HTTP + `ProductAPI` DTO Bridge**
2. **Electron Shell (Bundled Chromium + Node.js Main Process)**
3. **Extend Legacy Tkinter UI**

## Decision Outcome

Chosen option: **Option 1**.

- Serves the compiled SPA over an embedded local loopback HTTP server (`http_server=True`) rather than `file://`.
- Strips sensitive keys across all responses via `_json_safe`.
- Wraps expected `ProfileManagerError` refusals into `{ok: false, error: {code, message, profile}}` payloads unwrapped into `ProfileActionError` by [`../desktop/bridge-client.md`](../desktop/bridge-client.md).
- Attaches native Win32 `WM_SIZING` aspect-ratio constraints after the `shown` event and removes them synchronously inside `FormClosing`.

### Rejected Options

- **Electron**: Duplicates ~300–500 MB of Chromium binaries alongside the managed Ungoogled Chromium runtime and splits domain logic across two runtimes.
- **Tkinter**: High maintenance cost for rich interactive tables, modal transitions, theming, and high-DPI Windows rendering.

## Consequences

- **Good**: Lightweight host shell using OS-provided WebView2; strict zero-OS-privilege UI boundary; centralized domain safety.
- **Bad**: Requires WebView2 Runtime on Windows hosts and careful synchronization with native `FormClosing` disposal.
