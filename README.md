## V27 update notes
Use Updates > Check for updates > Update and restart. If the updater fails, close the control panel and run `git pull --ff-only` from the clone. Strict image guards require recapture after Roblox restarts. Auto-arrangement is off by default; Arrange now remains available. Drag the red circle and use the floating Confirm position or Cancel button. Keep the dashboard clear of target regions when pinned.

# Roblox Tool — V26 Preview

Windows 10/11. Run `Roblox Tool.bat` from the root of the authenticated Git clone. The GUI and launcher are combined in one file. Existing local data under `%LOCALAPPDATA%\RobloxDualLauncher` is not migrated or uploaded.

## Updates
The Updates tab checks origin/main at startup and on demand. Install requires a clean main branch and a fast-forward commit containing the unified BAT. Rollback restores the previous installed commit locally using `git reset --keep`; it does not push or rewrite remote history. Git Credential Manager supplies authentication. If checking fails, run `git fetch origin` in CMD to renew your sign-in.

## Verification
V26 is a development preview. Windows GUI, account launching, image capture, updater and rollback have not been live-tested. Keep V25 separately until verified. Test one account and one action first; only use automation where permitted.

Console modes: `Roblox Tool.bat /launcher`, `/timer`, `/afk`, `/play`. No bundled third-party binaries.
