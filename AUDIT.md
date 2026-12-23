# Architecture Audit Log & Backlog

> Last updated: `2026-12-24` · Strict **Zero-Executable-Code** & **Zero-Secret** compliance.

## Published Milestones

- **Pure-Architecture Baseline (`main`)**: Fresh orphan repository history containing only declarative architecture specs across clean semantic directories (`core/`, `desktop/`, `extensions/`, `contracts/`, `diagrams/`, `decisions/`, `docs/`), aligned with ISO/IEC/IEEE 29148:2018, ISO/IEC/IEEE 42010:2022, arc42, MADR 4.0.0, OpenAPI 3.2.1, AsyncAPI 3.0.0, DBML, and Mermaid (`strict`).

## 3-NO Boundary Audit Log

| Date | Milestone | Code Files | Secret Hits | Operational Runbooks |
|---|---|---|---|---|
| `2026-12-24` | Clean Pure-Architecture Baseline (`main`) | `0` | `0` | `0` |

## Pending Specifications

1. **Multi-Monitor Tiling ADR**: Document DPI-aware work-area selection and DWM extended frame inset compensation as a standalone ADR under `decisions/`.
2. **Export Schema Specification**: Add declarative JSON Schema definitions for account export interchange formats (`JSON`, `CSV`, `TXT`) inside `contracts/`.
3. **Interactive Dialog Wireframes**: Add state transition diagrams for batch import, folder management, and reorder conflict resolution under `desktop/`.
