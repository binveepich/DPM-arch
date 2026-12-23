# Folders Service

Provides metadata-only grouping and color-coded labeling (`config/folders.json`, `version = 1`) without ever relocating physical profile directories on disk.

## Schema & Validation Constraints

- Maximum `50` folders per workspace.
- **`id`**: Immutable `fld_<8-hex>` identifier.
- **`name`**: Normalized `1..30` character unique label.
- **`color`**: Strict `#RRGGBB` hex value (backed by a curated 10-color palette including Discord Blurple `#5865F2`).
- **`order`**: 1-based display position.

## Independent Optimistic Concurrency

`folders_revision` hashes **only**:
1. Sorted folder definitions `(id, name, color, order)`.
2. Valid `(profile_id, folder_id)` assignments.

Changes to `stt`, `last_opened_at`, account metadata, or proxy configuration are explicitly excluded—ensuring profile launches or STT reorders never cause spurious stale-revision conflicts inside the folder manager.

## Safety & Recovery

- Shares `CatalogWriteCoordinator` with `ProfileCatalogStore` for consistent cross-store serialization.
- Deletion requires confirmation and cleanly unassigns `folder_id` on affected profiles without touching profile data.
- Retains up to `10` folder mutation backups (`FOLDER_BACKUP_KEEP = 10`).
