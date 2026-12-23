# Window Placement & Native Constraints

Provides bounded Win32 window management strictly scoped to DPM-owned windows and Chromium child processes.

## Chromium Grid Tiling & Restoration (`window_placement`)

- **Strict Ownership Filter**: Enumerates visible top-level windows matching class `Chrome_WidgetWin_1` or `Chrome_WidgetWin_0` whose owning PID belongs to the managed profile process tree.
- **DWM Frame Inset Compensation**: Accounts for extended frame bounds (`DWMWA_EXTENDED_FRAME_BOUNDS`) and skips cloaked windows (`DWMWA_CLOAKED`) so tiled windows align visually without shadow gaps (`MAX_DWM_INSET = 32`).
- **Pre-Tile Snapshot & Restore**: Captures in-memory Win32 `WINDOWPLACEMENT` records (`showCmd`, `rcNormalPosition`) under a thread lock before tiling so operators can restore original window states.
- **Graceful Close**: Posts `WM_CLOSE` to owned Chromium HWNDs and reports `closed_count`, `already_closed_count`, and `failed_count`.

## Native Manager Aspect-Ratio Hook (`window_constraints`)

- Enforces a `16:9` aspect ratio and minimum size `(1312, 738)` on the DPM desktop window.
- Intercepts `WM_SIZING` and adjusts the supplied screen rectangle **in place** without calling `SetWindowPos`, eliminating resize feedback loops.
- Keyed by Python `Window` object identity (never reusable HWND integers).
- Installed only after the `shown` event fires and unwound synchronously inside `FormClosing` under a lock before native handle disposal.
