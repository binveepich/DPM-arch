# 11. Risks and Technical Debt

> arc42 Section 11 · Mapped to ISO/IEC/IEEE 42010:2022

## 11.1 Architectural Risks

| ID | Risk | Severity | Current Mitigation |
|---|---|---|---|
| **RISK-01** | **Plaintext Profile-Local Autofill Configuration**: Passwords, TOTP secrets, and pasted Discord tokens written to per-profile `Unpacked Extensions/discord-autofill-extension/config.js` are stored unencrypted on local disk, and account export intentionally writes plaintext files. | **High** | Strict isolation from `profiles.json`, DTOs, and session logs; explicit operator disclosure; OS-level account protection required. Future encrypted OS-keyring / DPAPI vault remains an open architectural enhancement. |
| **RISK-02** | **Upstream Release Naming / Host Drift**: `BrowserRuntimeService` depends on GitHub Releases API schema and the asset filename template `ungoogled-chromium_{tag}_windows_x64.zip`. | **Medium** | Host allowlist + strict SHA-256 verification fail closed on drift; manual offline placement of `browser/chrome.exe` + `auto_download: false` toggle provides a clean fallback. |
| **RISK-03** | **Win32 AccessDenied on Elevated Chromium Processes**: If a user launches Chromium elevated, standard-privilege `psutil` inspection may encounter `AccessDenied` when reading command lines. | **Medium** | Parent-process chain traversal (up to 10 hops) attempts recovery; if still unreadable, the inspector fails closed with `ProfileManagerError` rather than falsely assuming the profile is closed. |
| **RISK-04** | **No Automated Built-In Backup Scheduler**: Profile directories and configs are local-only; accidental OS-level deletion or disk failure causes data loss. | **Medium** | Short-term mutation backups exist for Chromium `Preferences` (`pin-*`, max 10) and folder mutations; full workspace backup remains the operator's responsibility. |

## 11.2 Known Technical Debt

| ID | Technical Debt Item | Impact | Planned Direction |
|---|---|---|---|
| **TD-01** | **Legacy Mirror & Tkinter Coexistence**: `LegacyStateStore`, `MirrorCoordinator`, and legacy `mobile` environment defaults remain wired to support pre-revamp data layouts. | Increases surface area in `storage` and `environment` policy modules. | Keep behind explicit opt-in flags; deprecate once legacy migration window closes. |
| **TD-02** | **Monolithic `ProductAPI` Facade**: `ProductAPI` currently aggregates profile, folder, runtime, import/export, proxy, window-placement, and telemetry bridge endpoints in a single large class. | Higher cognitive load when adding new bridge domains. | Decompose internally into domain-specific bridge routers while preserving the flat `window.pywebview.api` contract. |
| **TD-03** | **Absence of Automated Regression Harness in Distribution**: Automated test suites were separated from the clean distribution, making manual acceptance verification mandatory before releases. | Higher verification overhead per change. | Maintain strict declarative contracts (`05-contracts/`) and boundary verification gates. |
