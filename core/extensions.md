# Extension Management Service

Discovers read-only master unpacked extensions under `extensions/` and deploys validated per-profile copies into `<profile_dir>/Unpacked Extensions/`.

## Global Policy (`config/extensions.json`, v2)

Separates extensions into two tiers:
- **Required (`discord-autofill-extension`)**: Always included regardless of user toggle; never auto-pinned to the Chromium toolbar.
- **Optional (`discord-token-extractor-extension`, `discord-uid-scraper-extension`)**: Controlled explicitly via `enabled_extensions` / `disabled_extensions` (disjoint sets validated on save).

Legacy `v1` policies automatically migrate to `v2`, stripping required names from `enabled_extensions` so optional extractors remain opt-in.

## Staging & Containment Rules

- Verifies master source trees with `ensure_tree_has_no_links` before copying (rejects any symlink or NTFS reparse point).
- Rejects extension paths containing commas (Chromium `--load-extension` delimiter safety).
- Copies only into the profile's isolated `Unpacked Extensions/` directory; master sources remain strictly read-only.

## Automated Toolbar Pinning

For enabled **optional** extensions that declare a stable RSA public `key` in `manifest.json`:
1. Derives Chromium's 32-character `a..p` extension ID from the first 16 bytes of `SHA-256(base64_decode(key))`.
2. Creates a timestamped backup of the profile's Chromium `Preferences` file (`tmp/backups/pin-*`, retaining up to `10` batches).
3. Updates pinned toolbar preferences atomically when the profile is stopped.
