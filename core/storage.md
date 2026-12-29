# Storage & Concurrency Primitives

Encapsulates crash-safe, multi-process local JSON persistence without an external database server.

## Three-Tier Write Coordination (`CatalogWriteCoordinator`)

Keyed globally per canonical absolute catalog path (case-folded on Windows):
1. **Mutation Lock (`_mutation_lock`, `RLock`)**: Serializes read-modify-write sequences within the process (e.g., batch imports doing profile-local work before committing).
2. **Write Lock (`_write_lock`, `RLock`)**: Guards the shorter publication phase.
3. **Cross-Process Lock (`OperationLock`)**: Non-blocking OS file lock (`msvcrt.locking` on Windows / `fcntl.flock` on POSIX) on a sibling `.profiles.lock` file.

## Atomic Publication Protocol

1. Compare current disk bytes against thread-local `_loaded_bytes`; refuse if modified externally.
2. Validate schema version, unique JSON object keys (`_unique_keys`), containment rules, and zero forbidden sensitive keys.
3. Write UTF-8 JSON to a same-directory temporary file, `flush()`, and `os.fsync()`.
4. Re-read and re-validate the temporary file bytes before publishing.
5. Atomically swap with `Path.replace()`, retrying up to `5` times with exponential backoff (`20ms` base) on transient Windows sharing locks (`WinError 5/32`).

## Reading Without Repeating Work

Validating a catalog with hundreds of records is slow, and most reads find the same file. The store remembers the exact bytes that passed validation. If the file still has those bytes, it skips validation; if a single byte differs, it validates everything again. An edit made outside the app is therefore never trusted because of an earlier check.

Every read uses this shortcut, including the reads before a launch or a change. That is safe because identical bytes give the same answer.

While it validates or saves the catalog, the store also remembers which folder paths passed the safety check, for one run of the app. That folder is checked again when it matters; see [`../decisions/safe-status-caching.md`](../decisions/safe-status-caching.md).

## Legacy Compatibility Mirror (`MirrorCoordinator`)

When explicitly enabled, `MirrorCoordinator` performs compensating dual-write:
- Syncs catalog records into Chromium-shaped `data/Local State` first.
- Publishes `config/profiles.json` second.
- Restores the exact prior `Local State` bytes if catalog publication fails.
- Disables mirroring gracefully without corrupting state if `Local State` is unreadable.

## Fail-Closed Load Policy

Malformed or unexpectedly missing catalogs are **never silently repaired or overwritten**; errors preserve the on-disk file intact for inspection or restore.
