# DPM Arch — Discord Profile Manager Architecture Specification

> **Track Mode**: `PURE-ARCHITECTURE` (`DEV → ARCH-DOCS`, Zero-Executable-Code)
> **Standards**: ISO/IEC/IEEE 29148:2018 · ISO/IEC/IEEE 42010:2022 · arc42 · MADR 4.0.0 · OpenAPI 3.2.1 · AsyncAPI 3.0.0 · DBML · Mermaid (`strict`)

---

## Zero-Executable-Code Notice

This repository publishes **only** the declarative architecture, requirements, design decisions, state machines, diagrams, interface contracts, and conceptual data models of **Discord Profile Manager (DPM)**.

- **Zero Source Code**: Contains no executable source files, scripts, binaries, build definitions, or database migration scripts.
- **Zero Operational Runbooks**: Contains no installation commands, launch commands, deployment manifests, or live service endpoints.
- **Zero Secrets**: Contains no credentials, tokens, signing keys, or user data.

Engineers and AI-assisted architects can study, review, or independently re-implement the design from these specifications. The full commercial source implementation remains private; organizations or individuals seeking the battle-tested implementation or custom licensing should contact the repository owner directly.

---

## Specification Navigation Map

| Directory / File | Standard / Format | Scope |
|---|---|---|
| [`01-requirements/srs.md`](./01-requirements/srs.md) | ISO/IEC/IEEE 29148:2018 (Markdown) | System purpose, actors, functional requirements, business rules, security invariants, and non-functional requirements |
| [`02-architecture/`](./02-architecture/01-introduction-and-goals.md) | arc42 + ISO/IEC/IEEE 42010:2022 (12 sections) | Goals, constraints, context, solution strategy, building blocks, runtime flows, conceptual topology, crosscutting concepts, quality scenarios, and risks |
| [`03-decisions/`](./03-decisions/0001-desktop-shell-and-bridge-architecture.md) | MADR 4.0.0 (Markdown + YAML RACI) | Architecture Decision Records with drivers, options considered, rejected alternatives, and consequences |
| [`04-diagrams/`](./04-diagrams/system-context.mmd) | Mermaid (`securityLevel: 'strict'`) | System context, component topology, launch sequence, browser runtime state machine, token validation flow, and ER diagram |
| [`05-contracts/http/`](./05-contracts/http/desktop-bridge-openapi.yaml) | OpenAPI 3.2.1 (YAML) | Synchronous Python-authoritative desktop bridge DTO contracts and error refusal envelopes |
| [`05-contracts/events/`](./05-contracts/events/async-jobs-and-telemetry-asyncapi.yaml) | AsyncAPI 3.0.0 (YAML) | Asynchronous background job lifecycle, startup task telemetry, and redacted JSONL session log event schemas |
| [`06-data-model/dpm-data-model.dbml`](./06-data-model/dpm-data-model.dbml) | DBML | Conceptual entity definitions, storage boundaries, uniqueness constraints, and referential relationships |
| [`07-glossary/glossary.md`](./07-glossary/glossary.md) | Markdown | Ubiquitous language, Vietnamese UI-to-English domain mapping, and technical definitions |
| [`AUDIT_LOG.md`](./AUDIT_LOG.md) | Markdown | Published architecture milestones, `3-NO` boundary audit log, and open specification backlog |

---

## High-Level System Overview

**Discord Profile Manager (DPM)** is a Windows desktop application that manages isolated Chromium browser profiles for multi-account Discord workflows. Each profile maintains an independent browser user-data directory, deterministic runtime environment fingerprint parameters, optional unauthenticated proxy routing, staged unpacked browser extensions, and metadata-only organizational labels.

Core architectural pillars:
1. **Authoritative Local Backend + Thin Desktop UI**: A local backend owns all state, validation, process inspection, and filesystem containment; the desktop UI communicates strictly through a typed, JSON-safe DTO bridge with structured refusal envelopes.
2. **Fail-Closed Filesystem & Concurrency Discipline**: All managed paths enforce containment and reject symlinks/reparse points; persistent catalogs use atomic write-replace, cross-process file locking, and optimistic byte/revision concurrency.
3. **Strict Secret Isolation & Redaction**: Application catalogs, bridge DTOs, and session logs are structurally forbidden from persisting or returning credentials; secrets remain strictly transient or confined to profile-local extension configuration files.
4. **Self-Managed Browser Runtime with Single-Generation Rollback**: An isolated Ungoogled Chromium runtime is verified via HTTPS host allowlists and cryptographic digests, extracted in staging, and swapped atomically with a one-step rollback slot.
