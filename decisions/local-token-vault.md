---
status: accepted
date: 2026-12-29
---

# Keep a Local Token Vault in Plain Text

This record documents a decision already built into the app. It narrows [`secret-isolation.md`](./secret-isolation.md), which used to say that the profile's Autofill file was the only place a token is stored.

## The Problem

Users who manage many accounts needed their tokens grouped by label for use outside the app. Manual exports did the job, but they were out of date after the next change and also contained passwords.

## Options

1. **Manual exports only.** No new place for secrets, but the files go stale and contain more than needed.
2. **An encrypted vault.** Safer at rest. Other tools could not read it directly, and it needs key storage and a recovery path.
3. **A plain-text vault, maintained by the app.** Refreshed after most changes and readable by any tool, with the full risk of plain text.

## The Decision

Option 3. The vault holds tokens and account details, never passwords or 2FA secrets. It stays on the local disk.

## Consequences

- **Good:** the files match the labels in the app, with no export step.
- **Good:** the catalog, bridge answers and logs keep their old guarantee.
- **Bad:** one folder now gives access to every account. Before, an attacker had to visit each profile.
- **Bad:** a few changes, such as a bulk import of email accounts, do not refresh it, so it can be out of date.
- **Bad:** the vault also appears as a side effect of scanning or syncing accounts, which a user may not expect.
- **Open:** encryption at rest, a clear "remove the vault" action, and making the side effect a visible choice. See RISK-05 in [`../docs/risks.md`](../docs/risks.md).
