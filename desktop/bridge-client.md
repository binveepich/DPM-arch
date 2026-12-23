# Bridge Client (`bridge.js`)

The frontend gateway wrapping `window.pywebview.api` into predictable async calls with typed refusal errors and telemetry.

## Readiness Lifecycle

- Listens once for the `pywebviewready` event (or attaches immediately if `window.pywebview.api` is already present).
- Resolves queued listeners via `waitForBridge(timeout = 2500)` and `onBridgeReady(callback)`.
- Fails fast with `BridgeNotReadyError` (`BRIDGE_NOT_READY`) or `BridgeMethodUnavailableError` (`BRIDGE_METHOD_UNAVAILABLE`) when the host bridge is absent or mismatched.

## Refusal Unwrapping & Telemetry

- Invokes `api[method](...args)`.
- If the response matches `{ok: false, error}`, throws a typed `ProfileActionError` preserving `code`, `message`, and optional `profile` metadata so dialogs can display contextual guidance.
- Logs a warning (`bridge_slow_call`) whenever any non-telemetry bridge call exceeds `1000ms`, and logs structured failures (`bridge_call_failed`) via `sessionLogger`.
