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

# ADR-0002: Versioned JSON Catalog with Atomic Optimistic Persistence

## Context and Problem Statement

Earlier implementations relied directly on Chromium-shaped `data/Local State` files to track profiles. That format conflated browser-internal metadata with application-owned state (STT ordering, environment presets, proxy policies, folder labels) and lacked atomic write guarantees, schema validation, and cross-process concurrency protection on Windows.

## Decision Drivers

- Preserve human-inspectable, portable local files with zero external database server dependencies.
- Prevent torn writes, silent corruption, or lost updates under concurrent operations or transient Windows file sharing locks (`WinError 5/32`).
- Reject malformed or unexpectedly missing state files cleanly without silently overwriting user data.
- Maintain optional backward compatibility with legacy `data/Local State` consumers.

## Considered Options

1. **Versioned Application JSON Catalog (`config/profiles.json`, `version = 1`) + `CatalogWriteCoordinator` + Atomic Replace + Optional `MirrorCoordinator`**
2. **Embedded SQLite Database**
3. **Continue Using Chromium `data/Local State` as Primary Store**

## Decision Outcome

Chosen option: **Option 1 — Versioned Application JSON Catalog with Three-Tier Coordination and Atomic Optimistic Persistence**.

Every catalog write follows a strict protocol:
1. Acquire `CatalogWriteCoordinator` locks (process-local `_mutation_lock`, short `_write_lock`, and cross-process non-blocking `OperationLock` via `msvcrt.locking` / `fcntl.flock`).
2. Compare current on-disk bytes against thread-local `_loaded_bytes` to detect concurrent external modifications.
3. Validate schema version, duplicate keys, unique case-insensitive `profile_id` and `profile_directory` mappings, containment under `profiles/` or `data/`, and zero forbidden sensitive key names.
4. Write UTF-8 JSON to a same-directory temporary file, flush + `os.fsync()`, re-parse and re-validate, and atomically replace the target with bounded exponential backoff (`5` attempts) for transient Windows sharing locks.
5. When legacy mirroring is enabled, `MirrorCoordinator` writes `data/Local State` first and restores its exact prior bytes if catalog publication fails.

### Rejected Options

- **Embedded SQLite Database**: Rejected because binary database files reduce operator transparency for manual backup/inspection and introduce WAL/journal locking friction when users copy workspace folders across drives.
- **Chromium `Local State` as Primary Store**: Rejected because Chromium itself can mutate `Local State` schema and fields independently, risking silent loss of DPM-specific metadata.

## Consequences

- **Good**: Strong crash consistency, zero silent corruption, explicit conflict detection, and straightforward manual folder backup.
- **Bad**: Full-catalog JSON rewrite on each commit imposes linear serialization cost (acceptable up to the `9,999`-profile cap).
