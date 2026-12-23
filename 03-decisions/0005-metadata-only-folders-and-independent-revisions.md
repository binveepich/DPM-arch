---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Frontend & Domain Engineering
  informed: Independent Re-Implementers
---

# ADR-0005: Metadata-Only Folders and Independent Optimistic Concurrency Revisions

## Context and Problem Statement

Operators managing dozens or hundreds of Discord profiles need visual grouping (folders/labels with colors) alongside custom table ordering (`stt`). Moving physical profile directories on disk when reassigning a folder would break active Chromium `--user-data-dir` paths and risk partial filesystem failures. Additionally, coupling folder revisions to `last_opened_at` or `stt` updates would cause spurious optimistic-concurrency conflicts during routine profile launches.

## Decision Drivers

- Allow instant single and bulk folder reassignment without moving physical `--user-data-dir` directories on disk.
- Support up to `50` user-defined folders with validated names (`1..30` chars) and hex colors (`#RRGGBB`).
- Ensure concurrent profile launches, proxy edits, or STT reorders do not invalidate folder edits (and vice versa).

## Considered Options

1. **Metadata-Only `config/folders.json` + Profile `folder_id` Reference + Independent SHA-256 `folders_revision`**
2. **Physical Subdirectory Nesting (`profiles/<folder_name>/<profile_id>/`)**
3. **Single Monolithic Revision Counter Across All Profile Fields**

## Decision Outcome

Chosen option: **Option 1 — Metadata-Only Folders with Independent SHA-256 Revisions**.

- Folder definitions live in `config/folders.json` (`version = 1`), keyed by immutable `fld_<8-hex>` identifiers, coordinated through the same `CatalogWriteCoordinator` as `config/profiles.json`.
- Each profile record holds an optional `folder_id` metadata field; physical directories remain permanently anchored at `profiles/<id>/`.
- `folders_revision` computes a deterministic SHA-256 hash solely over sorted folder definitions (`id`, `name`, `color`, `order`) and valid `(profile_id, folder_id)` assignments, explicitly excluding `stt`, `last_opened_at`, account metadata, and proxy configuration.
- Profile STT reordering uses its own independent `base_revision` obtained via `begin_reorder`.

### Rejected Options

- **Physical Subdirectory Nesting**: Rejected because renaming or moving a folder would require closing running Chromium instances and mutating physical paths, breaking process identity tracking.
- **Single Monolithic Revision Counter**: Rejected because launching a profile (which updates `last_opened_at`) would cause an open folder-manager dialog to fail with false stale-revision errors.

## Consequences

- **Good**: Zero filesystem churn when organizing profiles; conflict-free concurrent workflows between labeling, launching, and reordering.
- **Bad**: Requires maintaining two synchronized revision computations (`folders_revision` and reorder `base_revision`) across backend and frontend state.
