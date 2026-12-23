# 10. Quality Requirements

> arc42 Section 10 · Mapped to ISO/IEC/IEEE 42010:2022

## 10.1 Quality Tree

- **Reliability & Data Safety**
  - Atomic crash-safe persistence
  - Fail-closed active-process gating
  - Recoverable browser runtime swaps
- **Security & Privacy**
  - Filesystem containment & zero symlink traversal
  - Zero-credential catalog & DTO hygiene
  - Automated telemetry redaction
- **Performance & Scalability**
  - Single-pass OS process status inspection
  - Non-blocking background job execution
- **Maintainability & Compatibility**
  - Dependency-injected domain services
  - Legacy state coexistence without silent mutation

## 10.2 Quality Scenarios

| ID | Attribute | Stimulus | Expected System Response |
|---|---|---|---|
| **QS-01** | **Data Safety** | A concurrent external edit or second manager instance modifies `config/profiles.json` while a profile update is in flight. | `OperationLock` serializes disk publication; optimistic `_loaded_bytes` comparison detects the mismatch and refuses the write without overwriting external changes. |
| **QS-02** | **Security** | A user pastes a malformed or credentialed proxy string (`user:pass@1.2.3.4:8080`) or a catalog file contains a `password` key. | `parse_proxy_string` rejects the input with `ProxyValidationError`; `ProfileCatalogStore._validate_field_names` refuses to load/save any sensitive key. |
| **QS-03** | **Process Isolation** | The operator attempts to delete a profile, modify its Autofill account, or update `browser/` while Chromium is running from that target. | `ChromiumProcessInspector` / `_runtime_process_ids` detects the active PID and returns a structured `profile_running` / `chromium_running` refusal before any filesystem mutation occurs. |
| **QS-04** | **Performance** | The workspace contains `500+` profiles and the UI triggers a status refresh. | `ChromiumProcessInspector.using_directories` walks the Windows process table once in a single pass using ancestor-indexed target lookup rather than `O(N × P)` per-profile scans. |
| **QS-05** | **Recoverability** | A newly downloaded Chromium archive fails SHA-256 verification or contains a zip-slip path (`../evil`). | `BrowserRuntimeService` aborts extraction inside `browser.staging/`, deletes temporary artifacts, and leaves `browser/` completely untouched. |
| **QS-06** | **Privacy** | A batch token import fails due to network timeout or HTTP 429 rate limiting. | `token_login` discards raw transport exceptions, maps the failure to a fixed reason code (`timeout` / `rate_limited`), and emits zero token bytes to UI responses or JSONL session logs. |
