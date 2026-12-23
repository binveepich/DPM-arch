# Accounts & Token Validation

Handles legacy-compatible Autofill credential staging and single/batch Discord user-token verification under strict secret isolation rules.

## Account Modes

- **`development`**: Disposable workspace compatibility mode preserving `email:password[:totp]` parsing for isolated tests.
- **`product`**: Interactive live profile mode persisting only non-sensitive metadata inside `profiles.json`. The single approved exception (`set_token_account`) writes a validated pasted token strictly to profile-local Autofill `config.js`.

## Pre-Write Safety Gates

- Refuses any account or token write with `profile_running` if the target profile's Chromium instance is open.
- Rejects placeholder strings matching `YOUR_[A-Z0-9_]*_HERE`.
- Refuses bot accounts (`token_bot`) and email collisions against existing profiles (`token_duplicate`) before mutating any profile or catalog.

## Token Validation Pipeline (`token_login`)

The only module in DPM that communicates with Discord's HTTP API (`GET https://discord.com/api/v9/users/@me`, raw `Authorization` header, standard library TLS client only):

1. **Local Hygiene**: Trims input, enforces length `20..200`, rejects whitespace and control characters.
2. **Bounded Concurrency**: Batch validation runs via `ThreadPoolExecutor` (`default 5`, `max 16`).
3. **Transport Caps**: `10s` request timeout, `64 KiB` max response body, `Retry-After` backoff capped at `30s`, User-Agent matched to installed Chromium build.
4. **Zero-Leak Error Normalization**: Every transport/HTTP failure discards raw exception text and maps to a fixed reason code (`invalid_format`, `unauthorized`, `forbidden`, `bot_account`, `missing_email`, `rate_limited`, `timeout`, `network_error`, `http_error`, `cancelled`, `internal_error`).

See sequence diagram: [`../diagrams/token-import.mmd`](../diagrams/token-import.mmd).
