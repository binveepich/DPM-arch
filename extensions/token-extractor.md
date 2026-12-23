# Discord Token Extractor Extension

- **Tier**: Optional opt-in (`config/extensions.json` v2)
- **Auto-Pin**: Eligible (stable MV3 RSA `key`)
- **Permissions**: `activeTab`, `scripting`, `clipboardWrite`
- **Host Scope**: `https://discord.com/*`, `https://discordapp.com/*`

## Interaction Flow

1. Activated exclusively on toolbar icon click (`chrome.action.onClicked`).
2. Validates the active tab URL targets Discord (`discord.com`, `discordapp.com`, `ptb.discord.com`, `canary.discord.com`).
3. Injects a transient script reading `localStorage` through an ephemeral iframe (checking `token`, `discord_token`, then substring fallback) and removes the iframe in `finally`.
4. Writes the result to clipboard via `navigator.clipboard.writeText`, falling back to a hidden textarea + `document.execCommand("copy")`.
5. Surfaces non-blocking feedback via an in-page dismissible toast (when scripting is permitted) plus a timed action badge flash.
