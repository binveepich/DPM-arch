# Glossary — Ubiquitous Language & Cross-Domain Terminology

> Standard Alignment: **arc42 Section 12** & **PURE-ARCHITECTURE Track 2**

This glossary defines the canonical English architectural terms used throughout `DPM Arch` and maps them to their domain invariants and Vietnamese UI equivalents.

---

## 1. Core Domain Terms

| Architectural Term | Vietnamese UI Term | Definition |
|---|---|---|
| **Profile** | Hồ sơ | An isolated browser environment consisting of one metadata record in the application catalog and one dedicated Chromium `--user-data-dir` directory. |
| **Profile Catalog** | Danh sách hồ sơ | The application-owned, versioned JSON registry (`config/profiles.json`, `version = 1`) holding non-sensitive metadata for all managed profiles. |
| **STT (Sequence Order)** | STT (Số thứ tự) | Stable 1-based integer display position (`1..N`) persisted per profile, decoupled from display name sorting and compacted contiguously on deletion. |
| **Folder / Label** | Thư mục / Nhãn | A metadata-only classification tag (`fld_<8-hex>`, name, hex color, order) stored in `config/folders.json` that groups profiles without moving files on disk. |
| **Account Mode** | Chế độ tài khoản | Operating boundary distinguishing `development` (disposable workspace testing) from `product` (interactive live profile management). |
| **Environment Preset** | Môi trường trình duyệt | A deterministic bundle of Chromium runtime identity parameters (platform, user-agent, locale, language order, IANA timezone, mobile/touch flags, and window size policy). |
| **Unauthenticated Proxy** | Proxy (không xác thực) | An endpoint-only proxy route (`scheme://host:port` for `http`, `https`, `socks4`, `socks5`); credentialed proxy strings are prohibited by policy. |
| **Browser Runtime** | Trình duyệt Chromium | The self-managed Ungoogled Chromium binary tree housed in `browser/`, accompanied by a single rollback slot (`browser.previous/`). |
| **Staged Extension** | Tiện ích đã triển khai | A read-only master unpacked Chromium extension copied and validated into a profile's isolated `Unpacked Extensions/` directory before launch. |
| **Required Extension** | Tiện ích bắt buộc | A built-in extension (currently `discord-autofill-extension`) enforced by policy for every profile and excluded from automatic toolbar pinning. |
| **Optional Extension** | Tiện ích tùy chọn | An opt-in extension (e.g., `discord-token-extractor-extension`, `discord-uid-scraper-extension`) controlled by `config/extensions.json` and eligible for automatic toolbar pinning when it declares a stable manifest `key`. |

---

## 2. Architectural & Safety Concepts

| Term | Definition |
|---|---|
| **Authoritative Desktop Bridge** | The typed IPC boundary (`window.pywebview.api` ↔ `ProductAPI`) through which the React UI invokes high-level domain operations without direct filesystem or process access. |
| **Refusal Envelope** | A structured response (`{ok: false, error: {code, message, profile}}`) representing an expected domain guard refusal (e.g., `profile_running`, `token_duplicate`, stale revision) without raising an unhandled bridge exception. |
| **CatalogWriteCoordinator** | Process-wide synchronization coordinator keyed by canonical catalog path, layering an in-process mutation lock, a short write lock, and a cross-process non-blocking file lock. |
| **Optimistic Byte Concurrency** | Storage invariant comparing current on-disk file bytes against thread-local `_loaded_bytes` before atomic replacement to detect external or concurrent modifications. |
| **Revision Token** | A deterministic SHA-256 hash representing the exact ordered state of a domain slice (e.g., `folders_revision` for folders/assignments, `base_revision` for profile STT reorder) used to reject stale UI mutations. |
| **Legacy Compatibility Mirror** | Optional compensating dual-write mechanism (`MirrorCoordinator`) syncing the application catalog to Chromium-shaped `data/Local State`, restoring the prior mirror bytes if catalog publication fails. |
| **Path Containment Guard (`checked_path`)** | Security validator verifying that a target path lexically and canonically resolves beneath its declared root with zero symlinks or Windows NTFS reparse points in any existing ancestor. |
| **Startup Grace Window** | Bounded post-spawn observation interval (`1.5s`, polled every `0.1s`) confirming a launched Chromium process survives initialization before reporting success. |
| **Pre-Tile Snapshot** | In-memory Win32 `WINDOWPLACEMENT` record captured per HWND before grid tiling so windows can be restored to their prior bounds and show states. |
| **Session Log (JSONL)** | Append-only, per-run diagnostic event stream (`logs/sessions/session_<timestamp>_<hex>.jsonl`, max `30` retained) enforcing automated key and regex redaction. |
| **3-NO Gate** | Publishing boundary for `PURE-ARCHITECTURE` repositories enforcing `0` code files, `0` secrets, and `0` operational runbooks. |
