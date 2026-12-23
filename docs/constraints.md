# Architecture Constraints

> Aligned with **arc42 Section 02**

## Technical Constraints

- **Windows 10/11 x64 Primary Target**: Uses Microsoft Edge WebView2, Win32 `user32`/`dwmapi` APIs, `msvcrt` file locking, and NTFS reparse-point checks.
- **Local-Only State**: Zero external database servers; all persistent state resides in versioned JSON files and isolated profile folders inside one explicit workspace root.
- **Minimal External Networking Stack**: Token validation and Chromium downloads use standard-library TLS/HTTP primitives with explicit host allowlists.
- **Loopback Asset Serving**: Compiled SPA ES modules must be served over local loopback HTTP rather than `file://` for WebView2 compatibility.

## Security & Policy Constraints

- **Unauthenticated Proxies Only**: Credentialed proxy strings and legacy `proxy_username`/`proxy_password` fields are rejected or stripped.
- **Zero Catalog Credentials**: Schema validation blocks any key matching sensitive fragments inside `config/profiles.json`.
- **Profile-Local Credential Sink**: Autofill credentials and pasted tokens reside solely in per-profile `Unpacked Extensions/discord-autofill-extension/config.js`.
- **Immutable Master Extensions**: Source extensions remain strictly read-only inputs; Chromium loads staged per-profile copies only.

## Compatibility Constraints

- Optional legacy mirroring (`MirrorCoordinator` → `data/Local State`) and legacy `mobile` environment presets remain supported without rewriting modern records.
- Architecture specs, contracts, and internal identifiers use canonical English; end-user UI messaging supports Vietnamese localization.
