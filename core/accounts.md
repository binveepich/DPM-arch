# Accounts & Token Validation

Handles legacy-compatible Autofill credential staging and single/batch Discord user-token verification under strict secret isolation rules.

## Account Modes

- **`development`**: Disposable workspace compatibility mode preserving `email:password[:totp]` parsing for isolated tests.
- **`product`**: Interactive live profile mode persisting only non-sensitive metadata inside `profiles.json`. The single approved exception (`set_token_account`) writes a validated pasted token to the profile-local Autofill `config.js`. Tokens can also be copied to the optional [local vault](./token-vault.md).

## Pre-Write Safety Gates

- Refuses any account or token write with `profile_running` if the target profile's Chromium instance is open.
- Rejects placeholder strings matching `YOUR_[A-Z0-9_]*_HERE`.
- Refuses bot accounts (`token_bot`) and email collisions against existing profiles (`token_duplicate`) before mutating any profile or catalog.

## Token Validation Pipeline (`token_login`)

The only module in DPM that communicates with Discord's HTTP API. It uses one read-only request, "who is the current user?", and the standard library TLS client:

1. **Local Hygiene**: Trims input, enforces length `20..200`, rejects whitespace and control characters.
2. **Bounded Concurrency**: Batch validation runs via `ThreadPoolExecutor` (`default 5`, `max 16`).
3. **Transport Caps**: `10s` request timeout, `64 KiB` max response body, `Retry-After` backoff capped at `30s`, User-Agent matched to installed Chromium build.
4. **Zero-Leak Error Normalization**: Every transport/HTTP failure discards raw exception text and maps to a fixed reason code (`invalid_format`, `unauthorized`, `forbidden`, `bot_account`, `missing_email`, `unexpected_response`, `rate_limited`, `timeout`, `network_error`, `http_error`, `cancelled`, `internal_error`, `socks_proxy_unsupported`).

Pasting a token to create a profile needs an account with an email, because the profile's name and the duplicate check depend on it.

This check uses the **direct connection**, even if the profile has a proxy. Only the account sync below goes through the proxy. See RISK-07 in [`../docs/risks.md`](../docs/risks.md).

## Account Sync

Local data shows which account a profile holds. It cannot show whether the session still works. The sync job (`discord-sync`) asks Discord, one profile at a time, and saves the account's details.

For each profile, in table order:

1. **Already known?** With `only_missing` (the default), a profile that has a username and an earlier sync is `skipped`. A session that expired since then is therefore not noticed; that needs a full refresh.
2. **No local token?** It is counted as `missing_auth`, and no request is sent.
3. **Wait.** The pause is 1.2 seconds by default, limited to 0.2 to 15, plus a random extra of up to 0.45 seconds or 30% of the pause, whichever is smaller. There is no pause before the first request.
4. **Ask Discord,** through the profile's own proxy when it has one.
5. **Record the answer.** `synced` saves the details. `dead` marks the session as expired: Discord refused the token (401 or 403), or its format is impossible. Anything else is `failed`: the saved state stays as it was, and the report gives the reason.

An account without an email is accepted here.

Three choices worth keeping in a rebuilt version:

- **A SOCKS proxy is refused, not bypassed.** This HTTP client cannot use one. Going direct would reveal the user's own address for an account they had placed behind a proxy, so the result is `socks_proxy_unsupported`.
- **"Could not check" is not "expired".** A timeout says something about the network, not about the account.
- **One write at the end.** Hundreds of small catalog writes would be slow and would collide with other work. In return, a crash in the middle loses that run's results. Cancelling does not: finished profiles are saved.

After a rate-limit answer the job waits as Discord asks, up to 30 seconds, and tries once more. A cancel request takes effect after that wait.

By default the job also rebuilds the [local vault](./token-vault.md) for **all** profiles.

### Saved Details

The catalog keeps `uid`, `username`, `global_name`, `email`, `phone`, `avatar`, `verified`, `mfa_enabled`, `premium_type`, `auth_status`, `synced_at` and `source`. Any other field name is refused, text is limited to 320 characters, and control characters are rejected. If the profile had no account email, the one from Discord fills it in.

## Export

An export writes one row per profile with 32 columns, as JSON, CSV or TXT. It contains passwords, 2FA secrets and tokens in plain text, because that is its purpose, so it only happens when the user asks.

Five columns were added after `discord_token`: `discord_uid`, `discord_username`, `discord_global_name`, `discord_phone` and `discord_auth_status`. A script that reads CSV or TXT by position must be updated, because every later column moved by five. Reading by name still works.

Columns and types: [`../contracts/schemas/export-record.schema.json`](../contracts/schemas/export-record.schema.json).

Diagrams: [`token-import.mmd`](../diagrams/token-import.mmd) and [`account-sync.mmd`](../diagrams/account-sync.mmd).
