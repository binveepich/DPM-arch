---
status: accepted
date: 2026-12-24
decision-makers:
  - DPM Lead Architect
raci:
  responsible: DPM Lead Architect
  accountable: Project Owner
  consulted: Desktop & Win32 Engineering
  informed: Independent Re-Implementers
---

# Bounded Win32 Window Tiling and DWM Inset Compensation

## Context and Problem Statement

Operators running many isolated Chromium windows simultaneously need one-click grid tiling, clean restoration to pre-tile positions, and graceful bulk closing—without accidentally moving unrelated user windows or leaving wide visual shadow gaps between tiled frames on Windows 10/11.

## Decision Drivers

- Restrict window manipulation strictly to visible top-level Chromium HWNDs owned by DPM-launched profile PID trees.
- Account for Windows Desktop Window Manager (DWM) invisible resize-border/shadow insets so adjacent tiled windows align crisply.
- Preserve pre-tile window show states (`maximized`, `minimized`, `normal`) and bounds so operators can restore their prior layout.
- Enforce a `16:9` aspect ratio (`1312×738` min) on the manager window itself without causing resize feedback loops.

## Considered Options

1. **PID-Owned Win32 Enumeration + DWM Extended Frame Inset Adjustment + In-Memory `WINDOWPLACEMENT` Snapshots + In-Place `WM_SIZING` Hook**
2. **Chromium CLI `--window-position` / `--window-size` Flags Only**
3. **Unbounded Window Title Matching (`EnumWindows` by title substring)**

## Decision Outcome

Chosen option: **Option 1**.

- **Strict Ownership Filter**: Matches only visible, unowned top-level HWNDs of class `Chrome_WidgetWin_1` or `Chrome_WidgetWin_0` whose thread-process PID belongs to a target profile's process tree; skips cloaked windows (`DWMWA_CLOAKED`).
- **DWM Frame Inset Compensation**: Compares `GetWindowRect` against `DWMWA_EXTENDED_FRAME_BOUNDS` (clamped at `MAX_DWM_INSET = 32px`) so visual edges sit flush inside the primary monitor work area (`SPI_GETWORKAREA`).
- **Pre-Tile Snapshot & Restore**: Stores `WINDOWPLACEMENT` structs in a lock-protected in-memory map keyed per HWND before tiling, enabling exact restoration and discarding stale entries on close.
- **Manager Window `WM_SIZING` Constraint**: Adjusts the rectangle supplied by `WM_SIZING` **in place** without calling `SetWindowPos`, keyed by Python `Window` object identity rather than reusable HWND integers, and unwound synchronously inside `FormClosing`.

### Rejected Options

- **CLI Flags Only**: Cannot retile already-running windows, restore prior states, or react cleanly to mixed profile counts.
- **Title Substring Matching**: Fragile and dangerous—can hijack unrelated browser windows or web apps containing "Discord" in the title.

## Consequences

- **Good**: Accurate, flush visual tiling strictly scoped to DPM-owned Chromium processes; zero resize feedback loops on the manager UI.
- **Bad**: Pre-tile snapshots live in process memory only (not persisted across manager restarts), and Win32 calls remain Windows-specific.
