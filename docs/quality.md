# Quality Requirements & Scenarios

> Aligned with **arc42 Section 10**

| ID | Attribute | Stimulus | Expected Response |
|---|---|---|---|
| **QS-01** | **Data Safety** | Another process or external editor modifies `config/profiles.json` mid-operation. | `OperationLock` serializes writes; `_loaded_bytes` mismatch rejects the stale commit without overwriting external data. |
| **QS-02** | **Security** | Credentialed proxy (`user:pass@host:port`) is submitted or a catalog contains a `password` key. | Proxy parser raises `ProxyValidationError`; catalog validator refuses load/save of sensitive keys. |
| **QS-03** | **Process Isolation** | Operator edits credentials, deletes a profile, or updates `browser/` while Chromium is active on that target. | Active process inspection fails closed (`profile_running` / `chromium_running`) prior to any disk mutation. |
| **QS-04** | **Scalability** | Workspace holds `500+` profiles during a status refresh. | Single-pass ancestor-indexed OS process inspection resolves status without `O(N × P)` table rescans. |
| **QS-05** | **Recoverability** | Downloaded Chromium archive fails SHA-256 verification or contains zip-slip entries. | Extraction aborts inside `browser.staging/`, temp files are cleaned, and `browser/` stays untouched. |
| **QS-06** | **Privacy** | Batch token import encounters timeout or HTTP 429 rate limiting. | Raw transport errors are discarded, normalized to fixed reason codes, and zero token bytes enter UI or JSONL logs. |
