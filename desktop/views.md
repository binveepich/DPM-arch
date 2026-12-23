# Views, Startup Gate & Dialog Architecture

## Startup Gate State Machine (`StartupGate`)

Transitions smoothly from the static pre-paint splash (`#boot-splash`) to the hydrated application without visual flicker:

```mermaid
%%{init: {'securityLevel': 'strict'}}%%
stateDiagram-v2
    [*] --> loading
    loading --> blocked: Critical startup task failed
    blocked --> loading: Operator retries
    loading --> mounting: Tasks completed (warnings logged non-blocking)
    mounting --> leaving: App reports mounted
    leaving --> app: Fade transition completes (0ms if reduced motion)
```

Startup tasks (`bridge`, `catalog`, `profiles`, `preferences`, `runtime`, `about`) report non-blocking issues via `report_startup_warning` to the session log.

## Primary Views & Component Groups

- **Dashboard Shell**: `LeftSidebar`, `DashboardToolbar`, `QuickLabelBar`, `ProfileTable`, `BulkActionBar`, `ReorderBar`, `BatchProgressBanner`, `Toasts`, and `AppErrorBoundary`.
- **Secondary Pages**: `SettingsPage` (browser runtime updates, optional extensions, preferences, session logs) and `AboutPage`.
- **Interactive Dialogs**: `ProfileEditorModal`, `BatchImportDialog`, `TokenImportDialog`, `FolderManagerDialog`, `ProxyCheckDialog`, and explicit confirmation guards (`ConfirmCloseProfilesDialog`, `ConfirmDeleteDialog`, `ConfirmFolderMoveDialog`, `ConfirmReorderDialog`).
- **Sensitive Input Primitives**: `SecretInput` and `MaskedTextarea` conceal transient credential pastes during editing without retaining them in table state.
