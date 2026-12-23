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

# Metadata-Only Folders and Independent Optimistic Revisions

## Context and Problem Statement

Moving physical `--user-data-dir` directories when assigning profiles to folders breaks active Chromium paths and risks partial filesystem failures. Coupling folder revisions to `stt` or `last_opened_at` causes false optimistic-concurrency conflicts during routine launches.

## Decision Drivers

- Enable instant single and bulk folder assignment with zero directory moves on disk.
- Support up to `50` validated folders (`1..30` chars, `#RRGGBB` color).
- Keep labeling, profile launching, and STT reordering conflict-free.

## Considered Options

1. **Metadata-Only `config/folders.json` + Profile `folder_id` + Independent SHA-256 `folders_revision`**
2. **Physical Subdirectory Nesting (`profiles/<folder>/<id>/`)**
3. **Single Monolithic Catalog Revision**

## Decision Outcome

Chosen option: **Option 1**.

- Folders use immutable `fld_<8-hex>` IDs inside `config/folders.json`, coordinated through the shared `CatalogWriteCoordinator`.
- Profiles hold an optional `folder_id` reference while physical directories remain permanently anchored at `profiles/<id>/`.
- `folders_revision` hashes only folder definitions and valid `(profile_id, folder_id)` assignments, independent of `stt`, `last_opened_at`, account, or proxy changes.
- STT reordering uses its own independent `base_revision` from `begin_reorder`.

### Rejected Options

- **Physical Nesting**: Forces closing running Chromium windows and moving live user-data trees on rename/reassign.
- **Monolithic Revision**: Causes launching a profile (`last_opened_at` update) to invalidate unrelated open folder edits.

## Consequences

- **Good**: Zero filesystem churn during organization and conflict-free concurrent workflows.
- **Bad**: Requires synchronizing two independent revision hashes across backend and frontend state.
