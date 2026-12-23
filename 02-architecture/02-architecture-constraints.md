# 02. Architecture Constraints

> arc42 Section 02 · Mapped to ISO/IEC/IEEE 42010:2022

## 2.1 Technical Constraints

| ID | Constraint | Rationale / Impact |
|---|---|---|
| **TC-01** | **Windows Desktop Primary Target (Windows 10/11 x64)** | Relies on Microsoft Edge WebView2 for the embedded desktop shell, Win32 `user32`/`dwmapi` APIs for window placement and aspect-ratio constraints, `msvcrt` file locking, and NTFS reparse-point checks. |
| **TC-02** | **Local-Only State Storage (No External Database Server)** | All persistent state lives in human-inspectable, versioned JSON files and profile directories inside a single explicit workspace root. |
| **TC-03** | **Minimal External Dependencies** | Token validation and Chromium release downloads rely strictly on standard HTTP/TLS primitives with explicit host allowlists rather than third-party HTTP/SDK frameworks. |
| **TC-04** | **WebView2 ES-Module Serving Constraint** | Embedded frontend assets must be served over a local loopback HTTP server provided by the desktop shell rather than `file://` URLs so ES modules load reliably in WebView2. |

## 2.2 Security & Policy Constraints

| ID | Constraint | Rationale / Impact |
|---|---|---|
| **SC-01** | **Unauthenticated Proxy Only** | Proxy configuration accepts only `scheme://host:port` (`http`, `https`, `socks4`, `socks5`). Credentialed proxy URLs and legacy `proxy_username`/`proxy_password` fields are rejected or stripped. |
| **SC-02** | **Zero Credentials in Application Catalog** | `config/profiles.json` schema validation strictly forbids any key containing `password`, `token`, `totp`, `cookie`, `session`, `credential`, or `secret`. |
| **SC-03** | **Profile-Local Credential Boundary** | Legacy-compatible Autofill credentials and pasted tokens are written solely to the profile's isolated `Unpacked Extensions/discord-autofill-extension/config.js` and are never exposed in normal bridge DTOs. |
| **SC-04** | **Read-Only Master Extension Registry** | Bundled extension sources under `extensions/` are immutable inputs; only staged per-profile copies are loaded into Chromium. |

## 2.3 Conventions & Compatibility Constraints

- **CC-01 (Legacy Compatibility)**: Optional dual-write mirroring to Chromium-shaped `data/Local State` (`MirrorCoordinator`) and legacy `mobile` environment presets are preserved for backward compatibility without polluting modern product records.
- **CC-02 (Bilingual Domain Separation)**: Architecture specifications, contracts, and internal identifiers use canonical English; end-user UI strings and refusal messages support Vietnamese localization.
