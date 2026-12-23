# DPM — Architecture Blueprint

> **Discord Profile Manager** · Pure-Architecture Specification Repository
> **Zero Executable Code** · **Zero Secrets** · **Zero Operational Runbooks**

DPM is a local-first Windows desktop application for orchestrating isolated Chromium browser profiles across multi-account Discord workflows. Each profile owns an independent user-data root, deterministic runtime identity settings, optional unauthenticated proxy routing, staged unpacked browser extensions, and metadata-only folder labels.

This repository mirrors the clean modular layout of the private production codebase—**using purely declarative specifications, diagrams, contracts, and data models**. Engineers and AI architects can inspect every subsystem boundary or independently re-implement the design from scratch; the full commercial implementation remains private.

---

```mermaid
%%{init: {'securityLevel': 'strict'}}%%
flowchart LR
    UI["desktop/\nWebView2 + React SPA"] <-->|"JSON-safe DTOs\n& Refusal Envelopes"| API["core/bridge\nProductAPI + JobManager"]
    API --> Domain["core/\nProfiles · Folders · Runtime · Launcher"]
    Domain --> Store["core/storage\nAtomic JSON · File Locks · Path Guards"]
    Domain --> Ext["extensions/\nAutofill · Token Extractor · UID Scraper"]
    Domain -.->|"Isolated Child Processes"| Browser["Ungoogled Chromium Instances"]
```

---

## Repository Map

Every top-level folder mirrors a real subsystem of DPM while containing only declarative specification files (`.md`, `.mmd`, `.yaml`, `.dbml`):

| Folder | Mirrors | Contents |
|---|---|---|
| [`core/`](./core/README.md) | Backend domain services | Module-by-module specs for bridge, profiles, folders, storage, accounts, extensions, runtime, launcher, environment, proxy, windows, and telemetry |
| [`desktop/`](./desktop/README.md) | Desktop UI shell | WebView2 shell lifecycle, bridge client, view/startup state machines, localization, theming, and error presentation |
| [`extensions/`](./extensions/README.md) | Bundled MV3 extensions | Architecture of required Autofill/TOTP extension and optional Token Extractor & UID Scraper extensions |
| [`contracts/`](./contracts/bridge.openapi.yaml) | Public & internal schemas | OpenAPI 3.2.1 desktop bridge contract, AsyncAPI 3.0.0 jobs/telemetry streams, and DBML conceptual data model |
| [`diagrams/`](./diagrams/context.mmd) | Visual models | Strict Mermaid diagrams for context, components, launch flow, runtime lifecycle, token import, and ER schema |
| [`decisions/`](./decisions/desktop-bridge.md) | Design decisions | MADR 4.0.0 ADRs capturing context, options, rejected alternatives, and trade-offs |
| [`docs/`](./docs/requirements.md) | Standards reference | ISO/IEC/IEEE 29148 requirements, constraints, conceptual topology, crosscutting concepts, quality scenarios, risks, and glossary |

---

## Quick Reading Path

1. **Big Picture**: Start with [`ARCHITECTURE.md`](./ARCHITECTURE.md) and [`diagrams/context.mmd`](./diagrams/context.mmd).
2. **Core Guarantees**: Read [`decisions/atomic-catalog.md`](./decisions/atomic-catalog.md), [`decisions/secret-isolation.md`](./decisions/secret-isolation.md), and [`docs/crosscutting.md`](./docs/crosscutting.md).
3. **Contracts & Data**: Inspect [`contracts/bridge.openapi.yaml`](./contracts/bridge.openapi.yaml), [`contracts/events.asyncapi.yaml`](./contracts/events.asyncapi.yaml), and [`contracts/schema.dbml`](./contracts/schema.dbml).
4. **Subsystem Deep Dives**: Browse [`core/`](./core/README.md), [`desktop/`](./desktop/README.md), and [`extensions/`](./extensions/README.md) just like an open-source codebase.

---

## Compliance Notice

This repository follows the **PURE-ARCHITECTURE (`3-NO`)** publishing contract:
- **0 Code Files**: No source code, scripts, binaries, build definitions, or SQL migrations.
- **0 Hidden Execution Surfaces**: Mermaid diagrams enforce `securityLevel: 'strict'` with no interactive JS callbacks.
- **0 Secrets & 0 Runbooks**: No credentials, keys, real user data, launch commands, or live endpoints.

Audit status and pending specification milestones are tracked in [`AUDIT.md`](./AUDIT.md).
