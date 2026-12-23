# 08. Crosscutting Concepts

> arc42 Section 08 · Mapped to ISO/IEC/IEEE 42010:2022

## 8.1 Security & Filesystem Containment
- **Path Containment (`checked_path`)**: Validates lexical containment, inspects every existing ancestor with `lstat()` to reject POSIX symlinks and Windows `FILE_ATTRIBUTE_REPARSE_POINT` (NTFS junctions/symlinks), and confirms canonical `resolve()` containment beneath the declared root.
- **Profile ID Hygiene (`validate_profile_id`)**: Rejects empty/untrimmed strings, trailing dots, `.` / `..`, `.deleting-*` staging prefixes, control characters (`< 32`), Windows reserved characters (`<>:"/\|?*`), and Windows reserved device names (`PureWindowsPath.is_reserved()`).
- **Pre-Copy Tree Verification (`ensure_tree_has_no_links`)**: Walks source trees with `followlinks=False` to reject any nested symlink or reparse point prior to extension staging or migration.

## 8.2 Secret Hygiene & Redaction
- **Catalog Prohibition**: `ProfileCatalogStore._validate_field_names` recursively scans all JSON keys and rejects any field containing `password`, `token`, `totp`, `cookie`, `session`, `credential`, or `secret`, plus removed legacy keys `proxy_username` and `proxy_password`.
- **Bridge DTO Sanitization**: `_json_safe` drops sensitive keys across arbitrary nested responses (exempting only `token_line_index`).
- **Telemetry Redaction**: `SessionLogManager` recursively strips sensitive keys (`SENSITIVE_EXACT_KEYS`, `SENSITIVE_SUBSTRINGS`), masks Discord user/MFA tokens, strips proxy basic-auth credentials, masks email local parts, and replaces workspace root and Windows user-home absolute paths with placeholders. Depth (`8`), item count (`50`), and string length (`1000`) are bounded.

## 8.3 Persistence, Locking & Optimistic Concurrency
- **Three-Tier Write Coordination**: `CatalogWriteCoordinator` layers a process-local `_mutation_lock` (`RLock`), a short `_write_lock` (`RLock`), and a cross-process non-blocking `OperationLock` (`msvcrt.locking` on Windows / `fcntl.flock` on POSIX).
- **Atomic Publish with Bounded Retry**: Writes UTF-8 JSON to a same-directory temp file, flushes + `os.fsync()`, re-parses and re-validates the candidate bytes, and executes `Path.replace()` with exponential backoff (`5` attempts, starting `20ms`) for transient Windows sharing locks (`WinError 5/32`).
- **Optimistic Byte & Revision Checks**: Stores track thread-local `_loaded_bytes` and reject writes if on-disk bytes changed mid-operation. Higher-level reorder and folder mutations additionally enforce SHA-256 revision tokens (`base_revision`, `folders_revision`).

## 8.4 Error Handling & Refusal Semantics
- **Domain Exception Hierarchy**: Root `ProfileManagerError` with specialized subclasses (`ProfileNotFoundError`, `ExtensionError`, `InvalidAccountFormatError`, `TokenLoginError`, `ProxyValidationError`, `ChromiumOpenError`, `ChromiumLaunchError`, `BrowserRuntimeError`, `FolderOperationRefused`).
- **Refusal-as-Data Decorator (`_bridge_refusals`)**: Converts expected `ProfileManagerError` exceptions into `{ok: false, error: {code, message, profile}}` payloads on the bridge, preventing noisy stack traces while allowing unexpected bugs to propagate cleanly. The frontend bridge converts these payloads into typed `ProfileActionError` instances.

## 8.5 Timestamp Determinism
- Canonical storage format is timezone-aware UTC ISO-8601 with second precision (`YYYY-MM-DDTHH:MM:SSZ`).
- `parse_last_opened` tolerates historical ISO-8601 offsets, local `dd/mm/yyyy HH:MM[:SS]`, and Unix seconds/milliseconds (`>= 1e11` threshold) without ever raising or corrupting catalog loads.

## 8.6 Internationalization & UI Preferences
- UI preferences (`theme`, `reduce_motion`, `light_effects`, language) are persisted independently in `config/ui_preferences.json`, decoupled from Chromium profile state.
- Backend emits stable machine-readable error codes (`profile_running`, `token_duplicate`, `chromium_launch_failed`, etc.); frontend `errorPresenter` maps codes to localized user messages.
