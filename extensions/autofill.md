# Discord Autofill Extension

- **Tier**: Required built-in (always staged, never auto-pinned)
- **Manifest Version**: MV3 (`content_scripts` matched to `https://discord.com/*`, `run_at: document_start`)
- **Modules**: `config.js` (per-profile local sink), `totp.js` (client-side TOTP generator), `content.js` (token injection & React-safe form autofill)

## Execution Flow

1. **One-Shot Token Injection (`document_start`)**:
   - Reads `ACCOUNT.discordToken` and `ACCOUNT.tokenAttemptId` from profile-local `config.js`.
   - Ignores template placeholders (`YOUR_*_HERE`) and non-`discord.com` hosts.
   - Skips if `localStorage.token` is already present or if the attempt guard key (`__dpm_token_tried_<tokenAttemptId>`) already ran—preventing infinite reload loops on rejected tokens.
   - Writes token + guard key to `localStorage` and triggers a single page reload.
2. **React-Safe Login & 2FA Watcher**:
   - Uses `HTMLInputElement.prototype` native value setter followed by bubbling `input` and `change` events so React state tracks filled values.
   - Fills email and password inputs once when empty.
   - Detects 6-digit OTP inputs (`autocomplete="one-time-code"` or aria-label match), derives the current TOTP code via `totp.js`, and populates once.

## Isolation Boundary

`config.js` inside each profile's staged copy is the **only** place account credentials or pasted tokens persist locally (see [`../decisions/secret-isolation.md`](../decisions/secret-isolation.md)).
