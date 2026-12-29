# Bridge & Job Coordinator (`ProductAPI`)

`ProductAPI` is the sole boundary between the WebView2 React UI and backend domain services. It exposes high-level domain operations rather than filesystem or process primitives.

## Key Guarantees

- **Refusal-as-Data (`_bridge_refusals`)**: Wraps bridge entry points so expected `ProfileManagerError` exceptions return `{ok: false, error: {code, message, profile}}` instead of raising tracebacks across `pywebview`. Unexpected errors still propagate to preserve debugging fidelity.
- **Conservative DTO Stripping (`_json_safe`)**: Recursively removes any dict key containing `password`, `totp`, `secret`, `token`, `cookie`, `session`, `credential`, or `authorization`. Only positional metadata (`token_line_index`) is explicitly allowlisted.
- **Compact Telemetry Summaries**: Each bridge call logs duration and an allowlisted subset of safe scalar result fields (`count`, `deleted`, `status`, `job_id`, `arranged_count`, etc.) to `SessionLogManager`.

## Background Job Manager (`JobManager`)

Long-running operations run off the UI thread and return an opaque `job_id` immediately:

| Started by | Job label |
|---|---|
| `launch_batch` | `batch-launch` |
| `import_accounts_txt` | `account-import` |
| `import_tokens_txt` | `token-import` |
| `check_proxy` | `proxy-check` |
| `start_discord_account_sync` | `discord-sync` |
| `install_browser_runtime`, `update_browser_runtime`, `rollback_browser_runtime` | Display text in the user's language; do not match on it |

The `job_id` comes back as plain text, not inside an object. Polling returns the state (`queued`, `running`, `completed`, `cancelled`, `failed`), a `progress` object, then `result` or `error`. Every `progress` has `completed` and `total`; some jobs add fields, such as `stage` for the browser runtime and the outcome counters for the account sync.

Two jobs run at the same time and the others wait. Cancelling is cooperative: the current item finishes first.

## Shapes That Surprise People

- `stt` is an integer in the catalog but zero-padded text such as `"0001"` in table rows.
- A table row says `name`, `last_opened` and nested `proxy`. The catalog says `display_name`, `last_opened_at` and flat `proxy_*` fields.
- Profile status is `Running`, `Closed` or `Error`, with a capital letter.
- `begin_reorder` returns `revision`; `reorder_profiles` expects the same value as `base_revision`.
- Deleting without `confirmed` is not a refusal. It returns `requires_confirmation: true` and deletes nothing.

See formal contracts: [`../contracts/bridge.openapi.yaml`](../contracts/bridge.openapi.yaml) and [`../contracts/events.asyncapi.yaml`](../contracts/events.asyncapi.yaml).
