# Architecture Overview

> Aligned with **arc42** and **ISO/IEC/IEEE 42010:2022** · Declarative Specification Only

**Discord Profile Manager (DPM)** separates presentation, authoritative domain orchestration, persistent local storage, OS process supervision, and read-only browser extension assets into crisp, single-responsibility boundaries.

## Architectural Pillars

1. **Authoritative Local Backend + Thin Desktop Shell** — The React/WebView2 interface never touches the filesystem or OS processes directly. Every operation crosses a typed JSON-safe DTO bridge where expected domain refusals return structured `{ok: false, error}` envelopes.
2. **Crash-Safe, Fail-Closed Persistence** — Application catalogs are versioned JSON files guarded by a three-tier write coordinator (in-process mutation lock, short write lock, cross-process non-blocking file lock), optimistic byte/revision checks, temp-file `fsync`, and atomic replacement.
3. **Strict Secret Isolation** — Central catalogs, bridge DTOs, and JSONL telemetry logs are structurally barred from storing or emitting credentials. On disk, secrets are plain text in three places only: the profile's Autofill file, files the user exports, and the optional [local token vault](./core/token-vault.md), which holds the tokens of every profile.
4. **Self-Managed Recoverable Browser Runtime** — Ungoogled Chromium is installed and updated independently via host-allowlisted HTTPS downloads, SHA-256 verification, isolated staging extraction, active-process refusal gates, and a single rollback slot.
5. **Independent Concurrency Domains** — Folder/label metadata lives outside the profile catalog's display ordering (`stt`), each protected by its own SHA-256 revision token so labeling, launching, and reordering never collide.

## Complete arc42 Navigation Map

| arc42 Section | Specification File |
|---|---|
| Introduction & Goals | [`docs/requirements.md`](./docs/requirements.md) |
| Architecture Constraints | [`docs/constraints.md`](./docs/constraints.md) |
| Context & Scope | [`diagrams/context.mmd`](./diagrams/context.mmd) · [`docs/topology.md`](./docs/topology.md) |
| Solution Strategy | [`decisions/desktop-bridge.md`](./decisions/desktop-bridge.md) · [`decisions/atomic-catalog.md`](./decisions/atomic-catalog.md) |
| Building Block View | [`core/README.md`](./core/README.md) · [`desktop/README.md`](./desktop/README.md) · [`extensions/README.md`](./extensions/README.md) · [`diagrams/components.mmd`](./diagrams/components.mmd) |
| Runtime View | [`diagrams/launch-flow.mmd`](./diagrams/launch-flow.mmd) · [`diagrams/runtime-lifecycle.mmd`](./diagrams/runtime-lifecycle.mmd) · [`diagrams/token-import.mmd`](./diagrams/token-import.mmd) · [`diagrams/account-sync.mmd`](./diagrams/account-sync.mmd) |
| Deployment View (Conceptual) | [`docs/topology.md`](./docs/topology.md) |
| Crosscutting Concepts | [`docs/crosscutting.md`](./docs/crosscutting.md) |
| Architecture Decisions | [`decisions/`](./decisions/desktop-bridge.md) (MADR 4.0.0) |
| Quality Requirements | [`docs/quality.md`](./docs/quality.md) |
| Risks & Technical Debt | [`docs/risks.md`](./docs/risks.md) |
| Glossary | [`docs/glossary.md`](./docs/glossary.md) |

## Subsystem Contracts

- **Synchronous Bridge API**: [`contracts/bridge.openapi.yaml`](./contracts/bridge.openapi.yaml) (OpenAPI 3.2.1)
- **Async Jobs & Telemetry Streams**: [`contracts/events.asyncapi.yaml`](./contracts/events.asyncapi.yaml) (AsyncAPI 3.0.0)
- **Conceptual Data Model**: [`contracts/schema.dbml`](./contracts/schema.dbml) (DBML)
