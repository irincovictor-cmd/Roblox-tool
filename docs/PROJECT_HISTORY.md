# Roblox Tool — Project History and Version Evolution

**Last reviewed:** 15 December 2026 (PHT)

This is a concise history of major design decisions and features. Version labels are project milestones; not every preview was a public release. For exact current implementation, use the main-branch source and AI_HANDOFF.md.

## Early control-panel and launcher line

### V23 — Saved Games Library
The uploaded V23 instructions describe a Windows 10/11 BAT + PowerShell control panel using Microsoft Edge and Roblox Player. It reused local RobloxDualLauncher account profiles, provided account selection and game launching, and added a saved public-game library. Play modes included each account's own default game, all selected accounts joining one public game, and all selected accounts joining one private server. Private-server invitations were stored separately with encryption. The dashboard could detect existing Roblox Player processes/windows and included a macro workspace.

Important historical file names:
- ROBLOX_CONTROL_PANEL.bat — old V23 dashboard.
- START ROBLOX LAUNCHER.bat — old console launcher.
- MENU TOGGLE TIMER.bat — wrapper for the old ESC/menu timer.
- PC SHUTDOWN TIMER.bat — wrapper for the shutdown timer.
- READ ME FIRST.txt — V23 usage guide.

These files are historical reference material, not the current V44.1 source.

### V22.1 / V23 — Process and window detection
Earlier work added a fallback to the actual Roblox process main window, explicit refresh, separate process and game-window counts, and PID-retained selection. Detection targets desktop RobloxPlayerBeta in the current Windows session. Detection behavior was not fully live-tested at the time.

### V24 — Unified macro engine
The macro concept combined mouse clicks, image detection, keyboard actions and waits. Image conditions could select different action branches. Repeating cycles supported 0 as infinite. F6 started and F8 stopped. Image detection was based on a captured region and was not a full-screen OCR or general computer-vision system.

### V28 — Input/targeting experiments
A historical iteration changed targeting toward sequential screen-coordinate actions and independent image actions, removing some target-window/process restrictions. This is not the current V44.1 contract: the current dashboard lets the user target all detected Roblox windows or a selected Roblox window. Inspect current code before assuming older targeting behavior still applies.

### V33 — Timing and usability changes
A reported issue was that automated clicks worked on ordinary Windows controls but failed to register inside Roblox. The cursor did not change to the clickable hand even when the click duration or delay was increased. V33 added a 100 ms cursor-settling interval, temporary click-marker hiding, error reporting, time-unit selectors (milliseconds, seconds, minutes and hours), and 1,000 ms defaults for click, wait and pass delay. Existing saved timings were retained.

### V34 — Pointer movement change
V34 replaced SetCursorPos pointer teleportation with standard Windows SendInput movement and retained the settling interval. This was a mitigation, not proof that Roblox accepted synthetic input. No game-specific hooks, drivers or device emulation were introduced.

## Macro editor and usability line

### V37 — Image conditions and layout editor
- Optional conditional action lists for Image Detect.
- Click-point thumbnails and portable image assets.
- Edit Layout with draggable click markers and resizable image rectangles.
- Save/Cancel behavior, proportional scaling on import when desktop bounds are present.
- Floating Pause/Stop bar; F6 start/pause/resume and F8 stop.
- Separate versioned macro data to preserve older libraries.

### V37.1 / V37.2
Fixed a C# using-block scope issue in the layout thumbnail constructor, improved startup compiler errors, anchored compact controls to the dashboard position, and added a temporary eye control to hide layout markers without changing coordinates.

### V38
Introduced the sidebar/page dashboard and consistent dark theme, action-list shortcuts, Ctrl+Z undo for the last 30 list changes in the current session, Windows installer/shortcuts/uninstaller and portable ZIP. Macro execution and saved data format were intended to remain unchanged.

### V39
Added macro recording for supported left/right clicks, holds and keys. Recording saved press durations and pauses; drags were skipped. Cursor movement eased toward click points.

### V40
Improved drag reordering and added multi-selection with Ctrl/Shift-click, Ctrl+A, group move/copy/remove and Ctrl+Up/Down movement.

### V41
Improved list rendering and drag performance with double buffering, thumbnail caching and reduced background process scanning during a drag.

### V42
Recording became one action that retained press lengths, pauses and overlapping key holds. Users could rename, repeat, wait or split a recording into individual actions. Older versions cannot read the recording action.

### V43
- Lazy-load action thumbnails and cap the thumbnail cache at 128 entries.
- Use a separate macro library (schema 2) and screenshot directory.
- Keep older macro libraries for rollback.
- Clean only unreferenced V43-generated screenshots at least 24 hours old, after successful save and verification of current and backup macro files.
- Abort in-app version changes if macro saving fails.
- Preserve cursor motion, timing, focus behavior, image matching and replay logic.

## Executable and updater line

### V44
- Repackaged the V43-based engine in a standalone Go Windows x64 executable.
- Per-user installer/uninstaller, Start menu/Desktop shortcuts and uninstall registration.
- Embedded engine; user does not need to manually launch an external BAT file.
- Routine dashboard startup without a visible PowerShell console.
- Per-user install; no admin required for ordinary installation.
- Existing V43 macro schema and local user-data locations retained.
- Account management still uses the interactive console; not yet the planned graphical Instance Manager.

### V44.1
Added the signed Git-free updater:
- Startup and manual update checks.
- Ed25519-signed update manifest.
- SHA-256/size validation.
- HTTPS GitHub release downloads.
- Staged executable replacement, previous-version backup, restart and readiness signal.
- Automatic rollback attempt and manual restore.
- The source implementation exists, but actual Windows update/rollback acceptance remains pending. A development build without the embedded public key intentionally has online updates disabled.

## Current direction

- Finish startup regression and live signed updater acceptance.
- Build the Account & Instance Manager as the next major feature.
- The current V44.1 UI has a unified Macros page; the owner has requested separate Auto Clicker and Macros areas in the future.
- Keep ordinary use free of unnecessary UAC elevation. Do not auto-click UAC Yes or bypass Windows security.
- V45 phone remote control is planned after updater and Instance Manager acceptance.

See AI_HANDOFF.md, docs/KNOWN_ISSUES.md and docs/ROADMAP.md for current state and next steps.
