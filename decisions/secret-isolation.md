---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Security Engineering
  informed: Independent Re-Implementers
---

# Credential Isolation and Strict Secret Hygiene Boundary

> **Changed on 2026-12-29.** Tokens can now also be stored in a local plain-text vault. See [`local-token-vault.md`](./local-token-vault.md). The rules below for passwords, the catalog, bridge answers and logs still apply.

## Context and Problem Statement

DPM supports optional login autofill (`email:password[:totp]`) and pasted Discord user tokens for user-owned accounts. Persisting secrets inside the central application catalog, returning them over the desktop bridge, or emitting them into logs creates unacceptable blast radius.

## Decision Drivers

- Keep `config/profiles.json`, `config/folders.json`, `config/extensions.json`, bridge DTOs, and JSONL logs free of credentials by construction.
- Support legacy-compatible Autofill workflows without a central unencrypted credential database.
- Ensure external token verification cannot leak secrets via stack traces, HTTP errors, or batch reports.

## Considered Options

1. **Multi-Layer Isolation (Profile-Local Autofill `config.js` Only + Catalog Prohibition + DTO Stripping + JSONL Redaction)**
2. **Encrypted Credentials Inside `config/profiles.json`**
3. **Plaintext Credentials Inside `config/profiles.json`**

## Decision Outcome

Chosen option: **Option 1**.

- `ProfileCatalogStore._validate_field_names` rejects sensitive key fragments recursively (`password`, `token`, `totp`, `cookie`, `session`, `credential`, `secret`, `proxy_username`, `proxy_password`).
- Credentials and pasted tokens are written to profile-local `Unpacked Extensions/discord-autofill-extension/config.js` when Chromium is stopped. When this was decided, that was the only place; the vault is now a second one for tokens.
- `token_login` discards raw exception strings and emits only fixed reason codes.
- `_json_safe` strips sensitive keys across bridge outputs (exempting only `token_line_index`), and `SessionLogManager` redacts keys, token regexes, proxy auth URLs, emails, and absolute user/workspace paths.

### Rejected Options

- **Encrypted Catalog Vault**: Deferred due to key management, DPAPI portability across machines, and recovery UX scope.
- **Plaintext Catalog**: Rejected due to severe disclosure risk when inspecting or sharing catalog metadata.

## Consequences

- **Good**: Central catalogs, UI DTOs, and diagnostic telemetry remain safe by construction.
- **Bad**: Profile-local Autofill `config.js` remains plaintext on local disk (documented in [`../docs/risks.md`](../docs/risks.md)).
