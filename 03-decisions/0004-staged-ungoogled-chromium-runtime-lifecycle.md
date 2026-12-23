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

# ADR-0004: Staged Ungoogled Chromium Runtime with Single-Generation Rollback

## Context and Problem Statement

Asking desktop users to manually find, download, verify, and extract a matching Windows x64 Ungoogled Chromium archive into `browser/` creates high onboarding friction and version drift. Conversely, naive auto-updaters risk bricking the browser folder mid-download, mutating live files while Chromium is running, or following untrusted redirect URLs.

## Decision Drivers

- Automate first-run installation of a tested pinned build without blocking desktop UI startup.
- Enforce strict supply-chain integrity (HTTPS host allowlist, size limits, SHA-256 verification, zip-slip/symlink rejection).
- Guarantee zero impact on `profiles/`, `config/`, `extensions/`, and `logs/` during any install, update, or rollback.
- Provide instant offline rollback if a newly updated Chromium release introduces regressions.

## Considered Options

1. **Self-Managed Staged Runtime (`browser/`, `browser.staging/`, `browser.previous/`) with Host Allowlist, SHA-256 Verification, and Process-Active Gate**
2. **In-Place Overwrite Extraction into `browser/`**
3. **Require Manual Browser Installation Only**

## Decision Outcome

Chosen option: **Option 1 — Self-Managed Staged Runtime with Single-Generation Rollback**.

- First-run installation targets `PINNED_TAG` (`152.0.7977.82-1.1` baseline); user-triggered updates target `UPDATE_TARGET = "latest"` via GitHub Releases API (`api.github.com`).
- `_SafeRedirectHandler` restricts all HTTP redirects to HTTPS on explicit allowlisted GitHub asset hosts (`github.com`, `objects.githubusercontent.com`, `release-assets.githubusercontent.com`).
- Downloads enforce strict caps (`2 MiB` API response, `512 MiB` archive, `2 GiB` extracted), verify the published SHA-256 digest, extract plain files into `browser.staging/`, and verify `chrome.exe` version metadata.
- Before swapping `browser.staging/` into `browser/`, `_runtime_process_ids` verifies zero running processes execute from `browser/`. The displaced build moves to `browser.previous/` (replacing any prior `browser.older/`), enabling one-click offline rollback via `browser.rollback/` scratch swap.
- Users may disable automatic startup checks via `config/browser_runtime.json` (`auto_download: false`) and supply `browser/chrome.exe` manually.

### Rejected Options

- **In-Place Overwrite Extraction**: Rejected because partial extraction failures or locked DLLs leave `browser/` corrupted with no rollback path.
- **Manual Installation Only**: Rejected due to poor usability for non-technical operators; retained strictly as an offline fallback.

## Consequences

- **Good**: Safe, recoverable, zero-touch browser lifecycle with strict blast-radius containment.
- **Bad**: Retaining `browser.previous/` roughly doubles browser binary disk usage (~800–1000 MB total after the first update).
