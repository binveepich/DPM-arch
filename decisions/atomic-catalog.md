---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Storage & Reliability Engineering
  informed: Independent Re-Implementers
---

# Versioned JSON Catalog with Atomic Optimistic Persistence

## Context and Problem Statement

Storing application metadata directly inside Chromium-shaped `data/Local State` conflated browser-internal state with DPM metadata (STT ordering, environment presets, proxy policy, folder labels) and lacked atomic writes, schema validation, and cross-process locking.

## Decision Drivers

- Preserve human-inspectable, portable local files with zero external database servers.
- Eliminate torn writes, silent corruption, and lost updates under concurrent access or transient Windows sharing locks (`WinError 5/32`).
- Never silently overwrite malformed or unexpectedly missing state files.
- Keep optional compatibility mirroring for legacy `Local State` consumers.

## Considered Options

1. **Versioned JSON Catalog (`config/profiles.json`, v1) + `CatalogWriteCoordinator` + Atomic Replace + Optional `MirrorCoordinator`**
2. **Embedded SQLite Database**
3. **Retain Chromium `Local State` as Primary Store**

## Decision Outcome

Chosen option: **Option 1**.

- Serializes mutations through three lock layers (`_mutation_lock`, `_write_lock`, cross-process `OperationLock`).
- Compares current disk bytes against thread-local `_loaded_bytes` before writing.
- Writes UTF-8 JSON to a same-directory temp file, flushes + `fsync()`, re-validates candidate bytes, and replaces atomically with bounded backoff (`5` attempts) on `WinError 5/32`.
- When mirroring is enabled, writes `data/Local State` first and restores exact prior bytes if catalog commit fails.

### Rejected Options

- **SQLite**: Binary format reduces manual backup/inspection transparency and adds WAL/journal friction when users copy workspace folders between drives.
- **Chromium `Local State`**: Browser updates can mutate schema independently and lose DPM-specific metadata.

## Consequences

- **Good**: Strong crash safety, zero silent corruption, explicit conflict detection, and simple folder-copy backups.
- **Bad**: Full-catalog rewrite imposes linear serialization cost (acceptable within the `9,999`-profile ceiling).
