# Quality Requirements & Scenarios

> Aligned with **arc42 Section 10**

| ID | Attribute | Stimulus | Expected Response |
|---|---|---|---|
| **QS-01** | **Data Safety** | Another process or external editor modifies `config/profiles.json` mid-operation. | `OperationLock` serializes writes; `_loaded_bytes` mismatch rejects the stale commit without overwriting external data. |
| **QS-02** | **Security** | Credentialed proxy (`user:pass@host:port`) is submitted or a catalog contains a `password` key. | Proxy parser raises `ProxyValidationError`; catalog validator refuses load/save of sensitive keys. |
| **QS-03** | **Process Isolation** | Operator edits credentials, deletes a profile, or updates `browser/` while Chromium is active on that target. | Credentials: refused with `profile_running`. Delete: a browser started by this run of the app is closed first; if one is still open, the profile is kept and reported with `profile_running`. Runtime: the job fails and `browser/` stays untouched. |
| **QS-04** | **Scalability** | Workspace holds `500+` profiles during a status refresh. | Single-pass ancestor-indexed OS process inspection resolves status without `O(N × P)` table rescans. |
| **QS-05** | **Recoverability** | Downloaded Chromium archive fails SHA-256 verification or contains zip-slip entries. | Extraction aborts inside `browser.staging/`, temp files are cleaned, and `browser/` stays untouched. |
| **QS-06** | **Privacy** | Batch token import encounters timeout or HTTP 429 rate limiting. | Raw transport errors are discarded, normalized to fixed reason codes, and zero token bytes enter UI or JSONL logs. |
| **QS-07** | **Performance** | The table refreshes the status of 360 profiles. | About 15 ms per refresh and 193 ms for the full list, measured on one machine (previously about 835 ms and 1023 ms). |
| **QS-08** | **Privacy** | The user searches with a complete token. | The answer has the matching profile ID and `token_exact`; the token appears in no answer or log. |
| **QS-09** | **Network Safety** | Account sync reaches a profile behind a SOCKS proxy. | No request is sent; the profile is reported as failed with `socks_proxy_unsupported`. |
| **QS-10** | **Responsiveness** | The user selects all rows in a list of several hundred. | Only rows near the visible area are part of the page, so the click takes about 9 ms (previously 60 to 100 ms). |
