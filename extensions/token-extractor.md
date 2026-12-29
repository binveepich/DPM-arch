# Discord Token Extractor Extension

- **Tier**: Optional opt-in (`config/extensions.json` v2)
- **Auto-Pin**: Eligible (stable MV3 RSA `key`)
- **Permissions**: `activeTab`, `scripting`, `clipboardWrite`
- **Host Scope**: the current and the former Discord domain, over HTTPS

## Interaction Flow

1. Activated exclusively on toolbar icon click (`chrome.action.onClicked`).
2. Validates the active tab URL is a Discord page: the main site, the former domain, or the PTB and Canary test versions.
3. Runs a short script in that tab to find the token of the signed-in account, then removes everything it added to the page.
4. Writes the result to clipboard via `navigator.clipboard.writeText`, falling back to a hidden textarea + `document.execCommand("copy")`.
5. Surfaces non-blocking feedback via an in-page dismissible toast (when scripting is permitted) plus a timed action badge flash.

## Several Accounts in One Browser

A click copies one token. When several accounts have been used, the extension chooses the active account if it can tell which one that is. Otherwise it copies the first one it finds, which may not be the account the user expects. Check the account after pasting.

If no account is found, nothing is copied and the message asks the user to sign in.

The limits have not changed: off by default, runs only on a click, works only on Discord pages, copies to the clipboard only.

How the token is found is left out on purpose, for the reason given in [`../core/account-index.md`](../core/account-index.md#left-out-on-purpose).
