# Bridge & Job Coordinator (`ProductAPI`)

`ProductAPI` is the sole boundary between the WebView2 React UI and backend domain services. It exposes high-level domain operations rather than filesystem or process primitives.

## Key Guarantees

- **Refusal-as-Data (`_bridge_refusals`)**: Wraps bridge entry points so expected `ProfileManagerError` exceptions return `{ok: false, error: {code, message, profile}}` instead of raising tracebacks across `pywebview`. Unexpected errors still propagate to preserve debugging fidelity.
- **Conservative DTO Stripping (`_json_safe`)**: Recursively removes any dict key containing `password`, `totp`, `secret`, `token`, `cookie`, `session`, `credential`, or `authorization`. Only positional metadata (`token_line_index`) is explicitly allowlisted.
- **Compact Telemetry Summaries**: Each bridge call logs duration and an allowlisted subset of safe scalar result fields (`count`, `deleted`, `status`, `job_id`, `arranged_count`, etc.) to `SessionLogManager`.

## Background Job Manager (`JobManager`)

Long-running operations run off the UI thread and return an opaque `job_id` immediately:
- `launch_batch`
- `import_accounts_txt`
- `import_tokens_txt`
- `check_proxy`
- `install_browser_runtime`
- `update_browser_runtime`
- `rollback_browser_runtime`

Each job exposes pollable state (`queued`, `running`, `completed`, `cancelled`, `failed`), progress counters (`completed`, `total`, `stage`), cooperative cancellation, and sanitized terminal outcome DTOs.

See formal contracts: [`../contracts/bridge.openapi.yaml`](../contracts/bridge.openapi.yaml) and [`../contracts/events.asyncapi.yaml`](../contracts/events.asyncapi.yaml).
