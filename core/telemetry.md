# Telemetry & Console Logging

Provides dual observability designed for post-mortem diagnosis with strict privacy guarantees.

## Per-Session JSONL Logs (`SessionLogManager`)

- **Location & Retention**: Append-only UTF-8 JSONL files under `logs/sessions/session_<YYYYMMDD_HHMMSS>_<6-hex>.jsonl` with a `latest.txt` pointer; prunes automatically beyond `30` retained sessions.
- **Sources & Levels**: `system`, `backend`, `frontend` × `info`, `warn`, `error`, sequenced monotonically per session (`seq`).
- **Automated Redaction Pipeline**:
  - Strips exact sensitive input keys (`text`, `raw_text`, `account_input`) and substring matches (`password`, `passwd`, `token`, `totp`, `secret`, `cookie`, `session`, `credential`, `authorization`), exempting only allowlisted session/line-index keys.
  - Regex-redacts Discord user tokens, `mfa.*` tokens, proxy basic-auth URLs, email local parts, workspace root paths, and Windows user-home absolute paths.
  - Enforces structural bounds: max nesting depth `8`, max collection items `50`, max string length `1000` chars.

## Console Logger (`cli_log`)

- Thread-safe UTF-8 stream reconfiguration with one-time Win32 VT100 ANSI opt-in.
- Respects `NO_COLOR`, `TERM=dumb`, and non-TTY streams cleanly.
- Displays privacy-preserving profile identifiers (`STT NNNN`) rather than account credentials.
