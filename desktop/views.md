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
- **Accounts and Vault**: `AccountSyncVaultDialog`, opened from the sidebar or from selected rows, starts scans and syncs and shows the vault's counts per label.
- **Interactive Dialogs**: `ProfileEditorModal`, `BatchImportDialog`, `TokenImportDialog`, `FolderManagerDialog`, `ProxyCheckDialog`, and explicit confirmation guards (`ConfirmCloseProfilesDialog`, `ConfirmDeleteDialog`, `ConfirmFolderMoveDialog`, `ConfirmReorderDialog`).
- **Sensitive Input Primitives**: `SecretInput` and `MaskedTextarea` conceal transient credential pastes during editing without retaining them in table state.

## Long Lists

Selecting all profiles in a list of several hundred used to take up to 100 ms, because every row was part of the page. Above 80 rows, the table now keeps only the rows near the visible area, plus 14 spare rows on each side so that scrolling does not show gaps. The window moves in steps of 8 rows, which avoids an update for every pixel scrolled. Empty rows above and below keep the scrollbar correct. The row height starts at an estimate of 46 pixels.

While the user reorders profiles, every row is present again, because dragging needs real rows to drop between.

Search and selection work on the data, not on the visible rows, so "select all" includes rows that are not on screen.

## Search

The search box accepts a name, UID, email, @username, phone number, a token or part of one, or mixed text. It answers from the rows already loaded and asks the backend only for token-like text. See [`../core/account-index.md`](../core/account-index.md).
