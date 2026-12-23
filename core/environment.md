# Environment Policy

Defines deterministic Chromium runtime identity presets, decoupled from desktop window geometry.

## Supported Presets

- **Active Runtime Presets**: `auto`, `desktop`, `windows_chromium`, `linux_chromium`, `android_chromium`, `custom`, `generated`.
- **Legacy Compatibility**: `mobile` (`390×844`, touch/mobile enabled) is retained strictly for pre-revamp saved records.
- **Product Schema Marker**: Modern records opt into `product-environment-v1`, ensuring older profiles are never silently rewritten during refresh.

## Identity & Geometry Decoupling

- Platform identity (e.g., `android_chromium` User-Agent and touch flags) does **not** force legacy phone-sized windows.
- Window sizing policies are independently configurable: `system`, `desktop` (`1280×800` default), or `custom`.
- Initial window placement uses explicit work-area bounds with fallback `(0, 0, 1920, 1040)`, margin `24px`, and gap `16px`.

## Windows-to-IANA Timezone Mapping

Maintains a deterministic lookup table translating Windows registry timezone keys (e.g., `SE Asia Standard Time`) into canonical IANA identifiers (e.g., `Asia/Ho_Chi_Minh`) so browser metadata remains consistent across Windows locales.
