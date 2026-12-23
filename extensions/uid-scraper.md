# Discord UID Scraper Extension

- **Tier**: Optional opt-in (`config/extensions.json` v2)
- **Auto-Pin**: Eligible (stable MV3 RSA `key`)
- **Permissions**: `activeTab`, `scripting`, `clipboardWrite`
- **Host Scope**: `*://*.discord.com/*`

## Three-Tier Public UID Resolution

Triggered strictly on toolbar icon click. Rejects non-Discord hosts and `/login` or `/register` routes. Runs extraction inside `world: "MAIN"` targeting 17–21 digit Discord snowflake IDs:

1. **Webpack `UserStore` Probe**: Temporarily pushes a probe chunk onto `webpackChunkdiscord_app` to call `getCurrentUser().id`, cleaning the chunk entry in `finally`.
2. **Hidden Iframe `localStorage` Fallback**: Reads `user_id_cache` if `UserStore` was not exposed.
3. **User-Area Avatar DOM Fallback**: Matches `/avatars/<snowflake>/` exclusively inside user-area panel selectors.

## Privilege-Separated Clipboard Copy

Clipboard writing executes in a separate `world: "ISOLATED"` script call so page-world code never touches extension clipboard privileges. Displays an in-page toast and timed toolbar badge summarizing success or failure.
