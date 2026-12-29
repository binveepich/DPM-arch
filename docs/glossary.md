# Glossary

> Aligned with **arc42 Section 12** · Ubiquitous Language & Vietnamese UI Mapping

## Core Domain Terms

| English Term | Vietnamese UI | Definition |
|---|---|---|
| **Profile** | Hồ sơ | Isolated browser environment pairing one catalog record with one Chromium `--user-data-dir`. |
| **Profile Catalog** | Danh sách hồ sơ | Versioned JSON registry (`config/profiles.json`, v1) storing non-sensitive profile metadata. |
| **STT** | STT (Số thứ tự) | Stable 1-based display position (`1..9999`), decoupled from display name sorting and compacted on delete. |
| **Folder / Label** | Thư mục / Nhãn | Metadata-only tag (`fld_<8-hex>`, name, `#RRGGBB`, order) grouping profiles without relocating files. |
| **Environment Preset** | Môi trường trình duyệt | Deterministic Chromium identity bundle (platform, User-Agent, locale, IANA timezone, mobile/touch, window bounds). |
| **Unauthenticated Proxy** | Proxy | Endpoint-only proxy route (`scheme://host:port`); embedded credentials forbidden. |
| **Browser Runtime** | Trình duyệt Chromium | Self-managed Ungoogled Chromium binary tree in `browser/` with rollback slot `browser.previous/`. |
| **Staged Extension** | Tiện ích đã triển khai | Read-only master MV3 extension copied into `<profile_dir>/Unpacked Extensions/`. |
| **Required Extension** | Tiện ích bắt buộc | Built-in extension always staged (`discord-autofill-extension`) and excluded from auto-pinning. |
| **Optional Extension** | Tiện ích tùy chọn | Opt-in extension controlled by `config/extensions.json` v2 and eligible for toolbar pinning. |
| **Account Index** | – | In-memory record of which account each profile holds, read from local data without network. |
| **Account Sync** | Đồng bộ | Paced job that asks Discord for account details and whether the session still works. |
| **Token Vault** | Kho Token | Optional plain-text local copy of all tokens, complete and grouped by label. |
| **Session State** | – | `local` (found, never checked), `missing`, `valid` or `dead` (shown as "Hết hạn"). |

## Architectural & Safety Terms

| Term | Definition |
|---|---|
| **Desktop Bridge** | Typed IPC boundary (`window.pywebview.api` ↔ `ProductAPI`) exposing domain operations without raw OS primitives. |
| **Refusal Envelope** | Structured `{ok: false, error: {code, message, profile}}` payload for expected domain refusals. |
| **CatalogWriteCoordinator** | Process-wide lock coordinator layering mutation `RLock`, write `RLock`, and cross-process OS file lock. |
| **Optimistic Byte Concurrency** | Pre-write comparison of current file bytes against thread-local `_loaded_bytes`. |
| **Revision Token** | Independent SHA-256 hash guarding folder mutations (`folders_revision`) or STT reordering (returned as `revision`, sent back as `base_revision`). |
| **Path Containment Guard** | `checked_path` validator enforcing root containment and rejecting symlinks/NTFS reparse points. |
| **Startup Grace Window** | `1.5s` post-spawn polling window confirming Chromium survives startup before committing `last_opened_at`. |
| **Pre-Tile Snapshot** | In-memory Win32 `WINDOWPLACEMENT` record allowing restoration of window states after grid tiling. |
| **Session Log (JSONL)** | Append-only, redacted diagnostic log stream (max `30` sessions retained under `logs/sessions/`). |
| **3-NO Gate** | `PURE-ARCHITECTURE` check enforcing `0` code files, `0` secrets, and `0` operational runbooks. |
