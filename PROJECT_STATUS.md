## V27 preview status
Published to main. Windows GUI, updater and multi-window behavior require local testing. Strict captures are tied to the original running process and window; recapture after game restart. Keep the dashboard clear of captured regions and click points. Old image guards without identity are skipped unless explicitly edited into across-target mode.

# Project status — V26 Preview

Source built from V25. Repository private: irincovictor-cmd/Roblox-tool. Single BAT and Git update logic implemented; static checks only. Initial source commit must be pushed from authenticated PC if connector cannot transfer the generated file.

Test: open GUI; account manager and Play; existing macro data; capture and clicker; startup update check; clean fast-forward update on test commit; rollback and re-update; verify dirty-tree refusal.

# Project status
Baseline: uploaded V23. V25 is a development preview, not Windows-tested.

## Implemented in source
Separate clicker, movable red circle during placement, per-action fixed-region image guard, image preview/test, millisecond settings, pin toggle, legacy data copy.

## Pending / limitations
- Windows PowerShell syntax and GUI runtime validation; actual Roblox input, screenshot and focus validation.
- Full-window image search, polling/wait-for-image timeout and configurable mismatch behaviors are not implemented. Current mismatch policy: skip action.
- Multiple simultaneously visible numbered markers and finite repeat count are not implemented; points are numbered in the list and displayed one at a time during placement.
- Auto Clicker delay is after a whole pass, not per click. Existing focus and release delays remain.
- No verification that game permits automation; use only where allowed.

## Smoke test
1. Close V23 and run V25. Check Play, Windows, Shutdown, Help and pin toggle.
2. Open one visible game, add a point, drag and save, move it, run once, stop with F8.
3. Create ordinary click, wait 500 ms, guarded click; capture and test a region. Save and reopen the action; verify the image thumbnail.
4. Test matching and nonmatching image, then restart V25 and verify persistence.
5. Confirm V23 macro file unchanged and existing game/account settings remain accessible.
