# Profiles Service

Manages the lifecycle of isolated browser profiles stored inside `config/profiles.json` (`version = 1`), supporting up to `9,999` displayed records.

## Record Identity & Path Rules

- **`profile_id`**: Unique case-insensitively on Windows; newly created profiles use `profile_NNNN`. Rejects reserved Windows device names, control chars, trailing dots, and `.deleting-*` prefixes.
- **`profile_directory`**: Relative path strictly anchored under `profiles/` or `data/`. Validated through `checked_path` on every read/write to block path traversal and NTFS reparse points.
- **`created_at` / `last_opened_at`**: Canonical UTC ISO-8601 (`YYYY-MM-DDTHH:MM:SSZ`). Legacy day-first and Unix second/millisecond (`>= 1e11`) `last_opened_at` shapes are tolerated safely without failing catalog load.

## Stable Ordering (`STT`)

- Every profile carries a 1-based integer `stt` independent of its `display_name`.
- `table_order` sorts strictly by `(usable_stt is None, stt, profile_id)`.
- New profiles receive `max(stt) + 1`.
- Deletions require explicit confirmation, fail closed if the target profile's Chromium process is active, and invoke `compact_stt` so remaining positions remain contiguous (`1..N`).

## Optimistic Reorder Protocol

1. UI invokes `begin_reorder` to capture current `ordered_ids` and a SHA-256 `base_revision`.
2. UI commits new order via `reorder_profiles(ordered_ids, base_revision)`.
3. If the catalog changed in the interim, the stale revision is refused with zero mutation.
