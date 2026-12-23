---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Systems & Release Engineering
  informed: Independent Re-Implementers
---

# Staged Ungoogled Chromium Runtime with Single-Generation Rollback

## Context and Problem Statement

Requiring operators to manually locate, verify, and extract matching Ungoogled Chromium builds into `browser/` causes high onboarding friction and version drift. Naive in-place updaters risk corrupting `browser/` mid-extraction or mutating binaries while Chromium is active.

## Decision Drivers

- Automate first-run installation of a tested pinned build without blocking desktop UI startup.
- Enforce HTTPS host allowlists, size limits, SHA-256 verification, and zip-slip/symlink rejection.
- Never touch `profiles/`, `config/`, `extensions/`, or `logs/` during install, update, or rollback.
- Support instant offline rollback to the immediately preceding build.

## Considered Options

1. **Staged Runtime (`browser/`, `browser.staging/`, `browser.previous/`) with Integrity Verification & Process Gate**
2. **In-Place Overwrite Extraction**
3. **Manual Installation Only**

## Decision Outcome

Chosen option: **Option 1**.

- First install targets `PINNED_TAG`; user-initiated updates target `latest` via `api.github.com`.
- `_SafeRedirectHandler` restricts redirects strictly to HTTPS on allowlisted GitHub asset hosts.
- Enforces bounded caps (`2 MiB` API, `512 MiB` archive, `2 GiB` extracted), verifies SHA-256 digests, extracts plain files into `browser.staging/`, and confirms `chrome.exe` version before swapping.
- Refuses swaps/rollbacks whenever `_runtime_process_ids` detects active processes running from `browser/`. Preserves the displaced build in `browser.previous/` for offline rollback.

### Rejected Options

- **In-Place Overwrite**: Leaves `browser/` broken on partial extraction or locked DLLs with no rollback option.
- **Manual Only**: High friction for non-technical operators; retained strictly as offline fallback (`auto_download: false`).

## Consequences

- **Good**: Safe, recoverable, zero-touch browser runtime management with isolated blast radius.
- **Bad**: Retaining `browser.previous/` doubles browser binary disk footprint (~800–1000 MB after first update).
