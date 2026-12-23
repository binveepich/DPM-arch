# Desktop Shell Architecture

> Declarative specification of the React + WebView2 desktop interface layer.

The desktop UI is a thin single-page application rendered inside Microsoft Edge WebView2 (`pywebview`), served over a local loopback HTTP server so ES modules load reliably. It holds zero direct filesystem, network, or process privileges.

## Specification Map

| Spec | Responsibility |
|---|---|
| [`bridge-client.md`](./bridge-client.md) | `pywebviewready` handshake, `call()` wrapper, `ProfileActionError`, and latency telemetry |
| [`views.md`](./views.md) | `StartupGate` lifecycle, workspace views, dialogs, and reusable UI primitives |
| [`localization.md`](./localization.md) | Vietnamese/English UI messaging, `errorPresenter` hygiene, preferences, and motion toggles |
