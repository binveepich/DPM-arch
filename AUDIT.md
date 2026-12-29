# Architecture Audit Log & Backlog

> Last updated: `2026-12-29` · Strict **Zero-Executable-Code** & **Zero-Secret** compliance.

## Published Milestones

- **Clean Pure-Architecture Baseline (`8a84fed`)**: Fresh orphan `main` history establishing unnumbered semantic directories (`core/`, `desktop/`, `extensions/`, `contracts/`, `diagrams/`, `decisions/`, `docs/`) aligned with ISO/IEC/IEEE 29148:2018, ISO/IEC/IEEE 42010:2022, arc42, MADR 4.0.0, OpenAPI 3.2.1, AsyncAPI 3.0.0, DBML, and Mermaid (`strict`).
- **Multi-Format Machine-Readable Expansion**: Added TOML manifest, Protobuf Edition 2024, Smithy 2.0, TypeSpec, Apache Avro (`BACKWARD_TRANSITIVE` & `FULL`), 7 JSON Schema Draft 2020-12 specs (including 27-column export schema), Structurizr C4 DSL, D2, Graphviz DOT, PlantUML SANDBOX, AsciiDoc reconstruction guide, reStructuredText conformance matrix, and standalone Win32 tiling ADR (`decisions/multi-monitor-tiling.md`) — totaling **16 distinct pure-specification formats**.
- **Sync with the app of 2026-12-29** (issues #5 to #13): contracts corrected against recorded answers from the app; account search, account sync, token vault, status caching, long lists, batch pacing and the 32-column export described. The earlier claim that tokens are stored in only one place was withdrawn.

## 3-NO Boundary Audit Log

| Date | Milestone | Spec Formats | Code Files | Hidden Exec Surfaces | Secret Hits | Operational Runbooks |
|---|---|---|---|---|---|---|
| `2026-12-24` | Clean Baseline (`8a84fed`) | `4` | `0` | `0` | `0` | `0` |
| `2026-12-24` | Multi-Format Expansion | `16` | `0` | `0` | `0` | `0` |
| `2026-12-29` | Sync with the app (#5 to #13) | `16` | `0` | `0` | `0` | `0` |

## Pending Specifications

0. **Mirror the project tree** (issue #14): same folders as `CLEAN`, contracts and diagrams beside their unit, a `REBUILD.md`, no format lists, no live addresses.
1. **Interactive Dialog State Machines**: Add PlantUML/Mermaid state diagrams for batch import, folder conflict resolution, and STT reorder UX flows under `desktop/`.
2. **Protocol Compatibility Vector Table**: Add declarative test-vector JSON fixtures (strictly synthetic, zero secrets) for proxy normalization, timestamp parsing, and extension ID derivation.
