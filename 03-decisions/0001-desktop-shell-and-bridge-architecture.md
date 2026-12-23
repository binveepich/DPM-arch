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

# ADR-0001: Desktop Shell and Python-Authoritative DTO Bridge

## Context and Problem Statement

DPM evolved from a legacy Tkinter desktop interface into a richer, high-density management UI supporting tables of up to `9,999` profiles, drag-and-drop STT reordering, folder/label popovers, batch progress banners, dark/light theme transitions, and Vietnamese localization. We needed a desktop UI architecture that delivers modern responsiveness while keeping OS process supervision, filesystem containment, and secret redaction strictly under a single authoritative backend.

## Decision Drivers

- Maintain low distribution overhead on Windows 10/11 without bundling a second full Chromium runtime solely for the management UI.
- Prevent the frontend UI layer from ever holding direct filesystem, registry, or OS process execution capabilities.
- Provide clean, predictable error semantics for expected domain refusals (e.g., profile currently open) without noisy unhandled bridge stack traces.
- Ensure ES-module web bundles load reliably inside the embedded Windows webview.

## Considered Options

1. **WebView2 Desktop Shell (`pywebview`) + React SPA over Local Loopback HTTP + Authoritative `ProductAPI` DTO Bridge**
2. **Electron Shell (Bundled Chromium + Node.js Main Process)**
3. **Retain and Extend Legacy Tkinter UI**

## Decision Outcome

Chosen option: **Option 1 — WebView2 Desktop Shell + React SPA over Local Loopback HTTP + Authoritative `ProductAPI` DTO Bridge**.

The desktop host serves the compiled SPA through an embedded local loopback HTTP server (`http_server=True`) rather than `file://`, binds a single `ProductAPI` facade to `window.pywebview.api`, and enforces:
- All bridge responses pass through `_json_safe` sensitive-key stripping.
- Expected `ProfileManagerError` refusals are caught by `_bridge_refusals` and returned as `{ok: false, error: {code, message, profile}}`, which the frontend `bridge.js` converts into a typed `ProfileActionError`.
- Native Win32 aspect-ratio and minimum-size constraints are attached only after the window `shown` event and cleanly removed synchronously during `FormClosing` before handle disposal.

### Rejected Options

- **Electron Shell**: Rejected because bundling a second Chromium runtime solely for the manager UI duplicates ~300–500 MB alongside the self-managed Ungoogled Chromium browser runtime and splits domain logic across Node.js and Python.
- **Extend Legacy Tkinter UI**: Rejected due to high maintenance cost for rich interactive tables, accessible modal animations, modern theming, and high-DPI Windows rendering.

## Consequences

- **Good**: Reuses the OS-provided Microsoft Edge WebView2 Runtime; enforces a strict zero-OS-privilege boundary for UI code; centralizes all security and concurrency invariants in Python domain services.
- **Bad**: Requires Microsoft Edge WebView2 Runtime on target Windows hosts and requires careful synchronization between native Win32 subclassing and WebView2 `FormClosing` lifecycle.
