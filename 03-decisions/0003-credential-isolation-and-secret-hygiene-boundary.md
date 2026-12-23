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

# ADR-0003: Credential Isolation and Strict Secret Hygiene Boundary

## Context and Problem Statement

DPM supports optional login autofill (`email:password[:totp]`) and Discord user-token login for user-owned accounts. Storing secrets inside the central application catalog, returning them over the desktop UI bridge, or leaking them into exception messages and diagnostic logs creates severe accidental disclosure risks.

## Decision Drivers

- Guarantee that `config/profiles.json`, `config/folders.json`, `config/extensions.json`, bridge DTOs, and JSONL session logs never persist or expose secrets.
- Support legacy-compatible per-profile Autofill extension workflows without introducing a central unencrypted credential database.
- Ensure external token validation (`GET /users/@me`) cannot leak tokens via stack traces, HTTP error strings, or batch import job reports.

## Considered Options

1. **Strict Multi-Layer Secret Isolation Boundary (Profile-Local Autofill `config.js` Only + Catalog Key Prohibition + Bridge DTO Stripping + JSONL Redaction)**
2. **Store Encrypted Credentials Inside `config/profiles.json`**
3. **Store Plaintext Credentials Inside `config/profiles.json` for Convenience**

## Decision Outcome

Chosen option: **Option 1 — Strict Multi-Layer Secret Isolation Boundary**.

- **Catalog Prohibition**: `ProfileCatalogStore._validate_field_names` recursively rejects any key containing `password`, `token`, `totp`, `cookie`, `session`, `credential`, `secret`, `proxy_username`, or `proxy_password`.
- **Transient Input & Profile-Local Sink**: Pasted tokens and `email:password[:totp]` inputs are accepted strictly as transient method parameters, validated (refusing execution if the profile's Chromium instance is open), and written solely to `<profile_dir>/Unpacked Extensions/discord-autofill-extension/config.js`.
- **Network Failure Normalization**: `token_login` catches all transport/HTTP errors, discards raw exception text, and maps outcomes strictly to fixed reason codes (`unauthorized`, `rate_limited`, `timeout`, `network_error`, etc.).
- **Bridge & Telemetry Hygiene**: `_json_safe` strips sensitive keys from all bridge outputs (exempting only positional `token_line_index`), and `SessionLogManager` redacts sensitive keys, Discord token patterns, proxy auth URLs, email local parts, and absolute user/workspace paths before writing JSONL.

### Rejected Options

- **Encrypted Credentials in `profiles.json`**: Deferred because key management, DPAPI portability across machines, and recovery UX were outside the v1 architecture scope; kept as a future enhancement.
- **Plaintext Credentials in `profiles.json`**: Rejected due to unacceptable blast radius when sharing or inspecting catalog metadata.

## Consequences

- **Good**: Central metadata and diagnostic logs are safe by construction; accidental leakage through UI state or error logs is structurally blocked.
- **Bad**: Profile-local Autofill `config.js` remains plaintext on local disk (documented explicitly in `RISK-01`), requiring OS-level user account protection.
