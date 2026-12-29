# DPM — Multi-Format Architecture Blueprint

> **Discord Profile Manager** · Pure-Architecture Specification Repository
> **16 Machine-Readable Formats** · **Zero Executable Code** · **Zero Secrets** · **Zero Runbooks**

DPM is a local-first Windows desktop system for orchestrating isolated Chromium browser profiles across multi-account Discord workflows. Each profile owns an independent user-data root, deterministic runtime identity settings, optional unauthenticated proxy routing, staged MV3 browser extensions, and metadata-only folder labels.

This repository deliberately publishes **only declarative specifications, formal IDLs, schemas, and architectural models** across 16 specialized machine-readable formats. Engineers and AI-assisted systems can parse the contracts to audit, analyze, or independently reconstruct a compatible implementation from scratch; the commercial production implementation remains private.

**Described version:** the current `CLEAN` snapshot of 2026-12-29. There is no numbered release yet.

---

## What Is New

| Update | Worth reading for | Issue |
|---|---|---|
| **[Token vault](./core/token-vault.md)** | How a convenience feature changed a [security decision](./decisions/local-token-vault.md), and what it costs | [#8](https://github.com/binveepich/DPM-arch/issues/8) |
| **[Contracts match the app](./core/bridge.md#shapes-that-surprise-people)** | Why documents that agree with each other can still all be wrong | [#5](https://github.com/binveepich/DPM-arch/issues/5) |
| **[Faster status refresh](./decisions/safe-status-caching.md)** | What is safe to reuse, and what must be checked again | [#9](https://github.com/binveepich/DPM-arch/issues/9) |
| **[Account search](./core/account-index.md)** | Searching by a secret without returning it | [#6](https://github.com/binveepich/DPM-arch/issues/6) |
| **[Account sync](./core/accounts.md#account-sync)** | Why "could not check" is not "expired" | [#7](https://github.com/binveepich/DPM-arch/issues/7) |
| [Long lists](./desktop/views.md#long-lists) | When to keep only the visible rows | [#10](https://github.com/binveepich/DPM-arch/issues/10) |
| [Batch launch](./core/launcher.md#batch-launch) | Waiting for the CPU, with a limit | [#11](https://github.com/binveepich/DPM-arch/issues/11) |
| [Export: 32 columns](./core/accounts.md#export) | **Breaking** for scripts that read columns by position | [#12](https://github.com/binveepich/DPM-arch/issues/12) |
| [Token extension](./extensions/token-extractor.md) | Browsers with several accounts | [#13](https://github.com/binveepich/DPM-arch/issues/13) |

Some details are left out on purpose, such as how tokens are located in browser storage.

---

```mermaid
%%{init: {'securityLevel': 'strict'}}%%
flowchart LR
    UI["desktop/\nWebView2 + React SPA"] <-->|"OpenAPI · Protobuf · Smithy · TypeSpec"| API["core/bridge\nProductAPI + JobManager"]
    API --> Domain["core/\nProfiles · Folders · Runtime · Launcher"]
    Domain --> Store["core/storage\nJSON Schema · DBML · Locks · Guards"]
    Domain --> Ext["extensions/\nAutofill · Token Extractor · UID Scraper"]
    API -.->|"AsyncAPI · Avro JSONL"| Obs["core/telemetry\nRedacted Session Stream"]
    Domain -.->|"Isolated Child Processes"| Browser["Ungoogled Chromium Instances"]
```

---

## Machine-Readable Format Stack (16 Formats)

Every file is strictly declarative—zero runnable code, zero emitters, zero build backends:

| Layer | Formats | Entry Artifacts |
|---|---|---|
| **Global Manifest** | **TOML** | [`architecture.toml`](./architecture.toml) |
| **Interface & Service IDLs** | **OpenAPI 3.2.1** · **AsyncAPI 3.0.0** · **Protobuf 2024** · **Smithy 2.0** · **TypeSpec** | [`contracts/bridge.openapi.yaml`](./contracts/bridge.openapi.yaml) · [`contracts/events.asyncapi.yaml`](./contracts/events.asyncapi.yaml) · [`contracts/bridge.proto`](./contracts/bridge.proto) · [`contracts/bridge.smithy`](./contracts/bridge.smithy) · [`contracts/bridge.tsp`](./contracts/bridge.tsp) |
| **Data & Event Schemas** | **JSON Schema 2020-12** · **Apache Avro** · **DBML** | [`contracts/schemas/`](./contracts/schemas/profiles.schema.json) · [`contracts/avro/`](./contracts/avro/session-log-event.avsc) · [`contracts/schema.dbml`](./contracts/schema.dbml) |
| **Architecture Modeling** | **Structurizr DSL** · **D2** · **Graphviz DOT** · **PlantUML** · **Mermaid (`strict`)** | [`diagrams/workspace.dsl`](./diagrams/workspace.dsl) · [`diagrams/architecture.d2`](./diagrams/architecture.d2) · [`diagrams/isolation-boundaries.d2`](./diagrams/isolation-boundaries.d2) · [`diagrams/dependencies.dot`](./diagrams/dependencies.dot) · [`diagrams/launch-and-lock.puml`](./diagrams/launch-and-lock.puml) · [`diagrams/runtime-swap.puml`](./diagrams/runtime-swap.puml) · [`diagrams/*.mmd`](./diagrams/context.mmd) |
| **Formal Documentation** | **Markdown** · **AsciiDoc** · **reStructuredText** | [`ARCHITECTURE.md`](./ARCHITECTURE.md) · [`docs/system-specification.adoc`](./docs/system-specification.adoc) · [`docs/conformance-matrix.rst`](./docs/conformance-matrix.rst) |

---

## Repository Map

| Folder / File | Contents |
|---|---|
| [`architecture.toml`](./architecture.toml) | Central machine-readable manifest (limits, timeouts, lock tiers, host allowlists, refusal codes) |
| [`core/`](./core/README.md) | Domain module specs (`bridge`, `profiles`, `folders`, `storage`, `accounts`, `account-index`, `token-vault`, `extensions`, `runtime`, `launcher`, `environment`, `proxy`, `windows`, `telemetry`) |
| [`desktop/`](./desktop/README.md) | WebView2 UI shell, bridge client, `StartupGate` state machine, localization, error presentation |
| [`extensions/`](./extensions/README.md) | MV3 extension specs (`autofill`, `token-extractor`, `uid-scraper`). `token-extractor` is optional and runs only when the user clicks it: it copies one token from the active Discord tab to the clipboard. With several accounts, check which one it copied |
| [`contracts/`](./contracts/bridge.openapi.yaml) | Multi-IDL API definitions, Avro event schemas, 7 JSON Schema Draft 2020-12 files, and DBML conceptual schema |
| [`diagrams/`](./diagrams/context.mmd) | Structurizr C4 DSL, D2, Graphviz DOT, PlantUML SANDBOX, and strict Mermaid models |
| [`decisions/`](./decisions/desktop-bridge.md) | Decision records capturing architectural trade-offs and rejected options |
| [`docs/`](./docs/requirements.md) | ISO 29148 SRS, arc42 reference docs, AsciiDoc reconstruction guide, and reST conformance matrix |

---

## Reading Order (For Architects & AI Systems)

1. Parse [`architecture.toml`](./architecture.toml) for every numeric bound, regex constraint, and allowlist.
2. Read [`docs/system-specification.adoc`](./docs/system-specification.adoc) and [`diagrams/workspace.dsl`](./diagrams/workspace.dsl) for the end-to-end layered blueprint.
3. Validate domain contracts against [`contracts/bridge.proto`](./contracts/bridge.proto), [`contracts/bridge.smithy`](./contracts/bridge.smithy), [`contracts/bridge.tsp`](./contracts/bridge.tsp), [`contracts/bridge.openapi.yaml`](./contracts/bridge.openapi.yaml), and [`contracts/schemas/`](./contracts/schemas/profiles.schema.json).
4. Verify invariants and traceability using [`docs/conformance-matrix.rst`](./docs/conformance-matrix.rst).

---

## Compliance Notice

Strictly governed by the **PURE-ARCHITECTURE (`3-NO`)** publishing gate:
- **0 Code Files**: No source code, scripts, binaries, build backends, emitters, or SQL migrations.
- **0 Hidden Execution Surfaces**: No Structurizr `!script`, no PlantUML `!function`/`!procedure`/Python blocks, no Mermaid `loose`/`click`, no AsciiDoc raw HTML passthrough.
- **0 Secrets & 0 Runbooks**: No credentials, signing keys, user data, launch commands, or live endpoints.

Audit history is tracked in [`AUDIT.md`](./AUDIT.md).
