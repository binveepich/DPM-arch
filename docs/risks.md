# Risks & Technical Debt

> Aligned with **arc42 Section 11**

## Architectural Risks

| ID | Risk | Severity | Mitigation |
|---|---|---|---|
| **RISK-01** | **Plaintext Profile-Local Autofill Config**: Passwords, TOTP secrets, and pasted tokens stored inside profile-local `config.js` (and explicit exports) are unencrypted on disk. | **High** | Excluded from catalogs, DTOs, and logs; explicit operator notice; OS-account protection required. Encrypted OS-keyring vault remains a future enhancement. |
| **RISK-02** | **Upstream Release Naming / Host Drift**: Runtime updater depends on GitHub Releases API schema and archive naming template. | **Medium** | Host allowlist + SHA-256 fail closed on drift; offline manual placement + `auto_download: false` fallback available. |
| **RISK-03** | **Elevated Chromium Process `AccessDenied`**: Standard-privilege inspection may hit `AccessDenied` on elevated child processes. | **Medium** | Traverses up to 10 parent Chromium processes; fails closed rather than assuming stopped state. |
| **RISK-04** | **No Automated Backup Scheduler**: Full workspace backups are manual; disk failure or accidental deletion causes data loss. | **Medium** | Short-term backups retained for `Preferences` (`pin-*`, max 10) and folder mutations. |

## Technical Debt

| ID | Item | Impact | Planned Direction |
|---|---|---|---|
| **TD-01** | **Legacy Mirror & Compatibility Paths**: `MirrorCoordinator` and `mobile` defaults add surface area in storage/environment modules. | Slightly higher maintenance complexity. | Keep behind opt-in flags; retire once legacy migration concludes. |
| **TD-02** | **Large `ProductAPI` Facade**: Consolidates all bridge domains inside one class. | Higher cognitive load when evolving individual domains. | Split internally into domain routers while keeping the flat bridge API intact. |
| **TD-03** | **Externalized Test Harness**: Automated suites are separated from clean release artifacts. | Manual acceptance verification required before releases. | Preserve strict declarative contracts under `contracts/` and `3-NO` boundary checks. |
