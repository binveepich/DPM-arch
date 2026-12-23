# Crosscutting Concepts

> Aligned with **arc42 Section 08**

- **Path Containment (`checked_path`)**: Checks lexical relativity, calls `lstat()` on every existing ancestor to reject POSIX symlinks and Windows `FILE_ATTRIBUTE_REPARSE_POINT`, and verifies canonical `resolve()` containment.
- **Profile ID Validation**: Rejects empty/untrimmed names, trailing dots, `.` / `..`, `.deleting-*` prefixes, control characters, illegal Windows chars, and reserved device names.
- **Secret Hygiene & Redaction**: Three concentric defenses—catalog key prohibition (`ProfileCatalogStore`), bridge DTO key stripping (`_json_safe`), and JSONL key/regex/path redaction (`SessionLogManager`).
- **Locking & Atomic Publish**: Three-tier `CatalogWriteCoordinator` (mutation `RLock`, write `RLock`, cross-process `OperationLock`), optimistic `_loaded_bytes` check, temp-file `fsync`, re-validation, and bounded retry replace (`WinError 5/32`).
- **Error Refusal Semantics**: Expected `ProfileManagerError` subclasses serialize as `{ok: false, error: {code, message, profile}}` across the bridge and unwrap into typed `ProfileActionError` instances on the frontend.
- **Timestamp Determinism**: Canonical UTC ISO-8601 (`YYYY-MM-DDTHH:MM:SSZ`), with tolerant parsing for legacy offsets, day-first local strings, and Unix seconds/milliseconds (`>= 1e11`).
- **Localization & Preferences**: Machine-readable backend error codes decoupled from Vietnamese UI presentation (`errorPresenter`); preferences cached locally and reconciled with `config/ui_preferences.json`.
