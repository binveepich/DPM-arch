# Localization, Error Presentation & UI Preferences

## Safe Error Presentation (`errorPresenter`)

Converts backend refusal envelopes and runtime exceptions into concise, safe Vietnamese operator messages while preventing raw tracebacks or file paths from leaking into the UI:

- Explicit code mappings for `profile_running`, `chromium_running`, `chromium_launch_failed`, `token_invalid`, `token_bot`, `token_duplicate`, `token_error`, `BRIDGE_NOT_READY`, and `BRIDGE_METHOD_UNAVAILABLE`.
- `isSafeVietnameseMessage` rejects multiline strings, excessively long text (`> 360` chars), strings lacking Vietnamese diacritics, and technical noise (`Traceback`, drive paths, Python exception names, snake_case internals).
- Pattern fallbacks translate common proxy, account format, delay, export, and job errors cleanly.
- Technical details are sanitized before being recorded in `sessionLogger`.

## UI Preferences & Motion (`uiPreferences`)

Local cache (`dpm.ui-preferences.v1`) synced with backend `config/ui_preferences.json`:
- **`theme`**: `dark` (default) or `light`.
- **`visible_columns`**: Subset of `account`, `environment`, `last_opened`.
- **`reduce_motion`**: Uses explicit tri-state tracking (`reduce_motion_explicit`) so an explicit user choice takes precedence over the OS `prefers-reduced-motion` media query.
- **`light_effects`**: Low-spec mode disabling transitions, animations, blur, and large shadows, applied pre-paint from local storage to prevent layout flash.
