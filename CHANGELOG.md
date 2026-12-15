## V44.1 Preview
- Add Git-free, signed GitHub Releases updater: startup modal, manual check, skip/remind, auto-check opt-out.
- Stage and verify release SHA-256, signed size and Ed25519 manifest, atomically replace only the current executable, preserve previous executable and restart.
- Automatic rollback on confirmed early exit before the dashboard is shown; manual restore and recovery documented. No new macro format or behavior change.
- Add release-signing utility and controlled draft-release workflow. Use the existing public Roblox-tool repository for signed releases; the protected draft workflow uses its built-in GitHub token. A configured publisher key and a published signed release are required before live updates are enabled; no private key or access token is bundled.
- Windows live updating and rollback still require verification.

## V44 Preview
- Standalone Windows x64 portable executable with embedded V43 engine; no BAT file to launch manually.
- Per-user setup and uninstall, desktop and Start menu shortcuts, no install elevation.
- Dashboard runs without a visible PowerShell console or routine startup questions.
- Manage Accounts no longer asks to disconnect running games. New batches retain a single confirmation when games would be closed.
- V43 macro schema, RAM optimization and cleanup retained. First-run dependency consent, UAC and sign-in remain explicit.
- Executables unsigned; cross-compiled and vetted on Linux, Windows runtime untested.

## V43 Preview
- Load action-list thumbnails on demand; cap the cache at 128 entries and dispose evicted bitmaps.
- Use an independent macro library (schema 2) and screenshot directory; retain older files for rollback.
- At normal shutdown, clean only unreferenced V43-generated screenshots older than 24 hours, protecting current and backup references. Cleanup skips unreadable or unsupported macro data.
- Abort in-app version changes if macro saving fails.
- No changes to click movement, timing, focus behavior, image matching, or replay logic. Windows runtime untested.

## V42 Preview
- A recording is saved as one action that keeps press lengths, pauses and keys held together. Edit renames it, sets repeat and wait, or splits it into separate actions.
- Export/import covers recordings. Older versions cannot read a recording action.
- Windows runtime untested.

## V41 Preview
- Action list redrawn with double buffering: no flicker while dragging. The dragged row follows the pointer and other rows slide to open a space; scrolling is smooth.
- A drop no longer reloads the list; click circles refresh shortly after. Thumbnails are cached. Background process scan pauses during a drag.
- Macro execution and saved data unchanged. Windows runtime untested.

## V40 Preview
- Smoother drag reorder: steady auto-scroll, one row per wheel notch, gold drop line, Esc cancels, list keeps its scroll position after changes.
- Multi-select with Ctrl/Shift+click (Ctrl+A all): move, copy or remove together. Ctrl+Up/Down moves the selection.
- Action list is taller. Macro execution and saved data unchanged. Windows runtime untested.

## V39 Preview
- Record button: captures left/right clicks, holds and supported keys into the current macro. F8 or the floating bar stops. Drags are skipped; overlapping keys replay one after another.
- Action list thumbnails are larger and mark the click spot.
- Pointer now eases to each click point instead of jumping.
- Saved data format unchanged. Windows runtime untested.

## V38 Preview
- New window layout: sidebar navigation, page titles, consistent dark theme for the dashboard, action dialogs and floating bar.
- Action list shortcuts: Enter edit, Del remove, Ctrl+D duplicate, Ctrl+Z undo (last 30 list changes, this session only).
- "Select all" now toggles all / none. Clearer macro labels and tooltips.
- Windows installer (Setup.exe) with shortcuts and uninstaller, plus a portable ZIP.
- Macro engine, launcher logic and saved data format unchanged. Windows runtime untested.

## V37.2 Preview
- Anchor compact controls to the current dashboard position on start/resume.
- Eye button temporarily hides layout markers and disables marker hit-testing until shown again.
- No changes to macro execution, saved data or import/export. Windows runtime untested.

## V37.1 Preview
- Correct C# using-block scope in layout reference thumbnail constructor.
- Display detailed startup compiler errors.
- Windows compilation and runtime tests pending. No macro or configuration behavior changed.

# V37 Preview
- Optional conditional children integrated into Image Detect editor; empty list restores default click.
- Small screenshot thumbnails for point clicks, portable exports, and layout adjustments.
- Global Edit Layout with movable click circles and resizable image rectangles, selected reference thumbnail, and Save/Cancel.
- Proportional coordinate and region scaling on import, scaled reference matching with existing dimming check.
- Floating Pause/Stop bar; dashboard Resume; F6 start/pause/resume, F8 stop.
- Separate V37 macro data file, preserves prior files.
- Launcher unchanged. Windows live testing pending.
