# 04. Solution Strategy

> arc42 Section 04 · Mapped to ISO/IEC/IEEE 42010:2022

| Quality Goal / Problem | Architectural Decision | Reference |
|---|---|---|
| **Thin UI with Authoritative Business Rules** | Adopt a desktop webview shell (React/Vite SPA over local loopback HTTP) backed by a Python-authoritative `ProductAPI` facade that exposes domain operations rather than OS primitives. | [`ADR-0001`](../03-decisions/0001-desktop-shell-and-bridge-architecture.md) |
| **Crash-Safe, Concurrent Local Persistence** | Store application metadata in versioned JSON catalogs guarded by a three-tier `CatalogWriteCoordinator` (in-process mutation lock, short write lock, cross-process OS lock), atomic temp-file replacement, and optimistic byte checks. | [`ADR-0002`](../03-decisions/0002-versioned-catalog-and-atomic-optimistic-persistence.md) |
| **Zero Secret Leakage Across Layers** | Enforce a hard boundary between non-sensitive catalog metadata and profile-local Autofill `config.js`. Strip sensitive keys in bridge DTO serialization, normalize external transport failures to fixed reason codes, and redact all JSONL session logs. | [`ADR-0003`](../03-decisions/0003-credential-isolation-and-secret-hygiene-boundary.md) |
| **Zero-Touch, Recoverable Browser Runtime** | Manage Ungoogled Chromium independently in `browser/` using host-allowlisted HTTPS downloads, SHA-256 verification, staging extraction (`browser.staging/`), active-process refusal gates, and single-generation rollback (`browser.previous/`). | [`ADR-0004`](../03-decisions/0004-staged-ungoogled-chromium-runtime-lifecycle.md) |
| **Conflict-Free Classification & Ordering** | Separate folder/label metadata (`config/folders.json`) from profile display ordering (`stt` in `config/profiles.json`), each protected by independent SHA-256 optimistic concurrency revision tokens. | [`ADR-0005`](../03-decisions/0005-metadata-only-folders-and-independent-revisions.md) |
| **Non-Blocking Long Operations** | Run batch launches, batch imports, proxy checks, and browser runtime downloads inside a managed background `JobManager` exposing pollable progress snapshots and cooperative cancellation flags. | [`06-runtime-view.md`](./06-runtime-view.md) |
