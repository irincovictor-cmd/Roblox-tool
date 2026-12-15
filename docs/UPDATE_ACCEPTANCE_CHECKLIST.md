# Signed update acceptance checklist

**Date:** December 15, 2026. **Priority:** current release gate, before new features.

## Evidence and known issue
- Signing: [run 49528944564](https://github.com/irincovictor-cmd/Roblox-tool/actions/runs/49528944564) passed; v44.1.0 draft exists with RobloxTool.exe, RobloxTool-V44.1-Preview-Setup.exe, update.json and SHA256SUMS.txt. It predates the startup fix; do not publish it.
- Observed on owner's Windows laptop: hidden dashboard, old background engine, duplicate-instance warnings; terminating verified stale tool engine did not by itself resolve startup. Roblox Player should not be stopped.
- [Fix e23875e](https://github.com/irincovictor-cmd/Roblox-tool/commit/e23875e7465126fc8a04b5984ec7f58da2a7ba01): keep CREATE_NO_WINDOW and set HideWindow=false specifically for dashboard PowerShell child. Add phase logging at %LOCALAPPDATA%\RobloxToolRuntime\startup.log (no credentials or account values). Exact original failure mechanism is inferred, not independently reproduced.
- [Windows CI 49533499691](https://github.com/irincovictor-cmd/Roblox-tool/actions/runs/49533499691) passed. Owner confirmed temporary development build dashboard appeared. The temporary build lacks a pinned public key; it cannot test online signed updates.

## A — Startup regression (current)
- [x] Corrected local executable displays dashboard (owner report).
- [x] Corrected source Windows CI passes.
- [ ] Close and reopen three times; confirm no lingering tool engine and no visible routine console.
- [ ] Start Roblox first, open tool, confirm existing game windows detected and remain running.
- [ ] Confirm existing accounts, saved games, macros and snips available.
- [ ] Run an existing macro, stop it normally and verify F8.
- [ ] Close tool while game is open; game remains running.
- [ ] Verify duplicate launch handling; no second input engine. Improve recovery/foreground activation if necessary; don't automatically kill processes with unsaved work.
- [ ] Clarify setup text: close older Roblox Tool dashboards, not Roblox Player.
- [ ] Address second cleanup path in new-batch launch: no newly appearing Roblox process may be closed without explicit authorization.

## B — Fresh signed bootstrap (proposed v44.1.1)
1. Complete necessary startup fixes, bump currentVersion and relevant version labels, build output names, release notes and tests. Do not reuse the old draft's version or assets. Maintain updater mutex compatibility.
2. Push and review Windows CI. Manually run Prepare signed public release draft on main with matching version; approve protected release environment.
3. Verify draft assets and signing success. Use the existing release key; never regenerate it merely to release a version.
4. Download corrected setup and portable EXE as owner. Back up local macro/config files securely; do not export browser sessions to GitHub.
5. Install and test both builds with existing games open. Confirm account and macro data survives; offline startup works. Draft not visible to public latest-release endpoint.
6. On owner approval, publish corrected bootstrap as an ordinary Latest release only if ready for that public exposure. Ordinary users need neither Go nor Git. If public exposure is unwanted, a separate controlled release fixture/channel must be implemented first. A prerelease/draft is not returned by the public latest endpoint.

## C — Actual update test (proposed v44.2.0)
- [ ] Prepare a small visible change, increase version, build and sign a fresh draft. Test directly before publishing.
- [ ] Publish as Latest only after owner approval and pre-publication checks; open signed bootstrap and verify update notification.
- [ ] Test Yes (download, verify, replace, restart), No (skip version), Cancel (remind next launch), manual check and startup opt-out.
- [ ] Verify version and previous EXE backup, original shortcut, accounts, macros and game windows preserved.
- [ ] Test installed and portable targets separately; confirm no Git dependency.
- [ ] Equal/older versions do not prompt; offline/network failure allows normal startup; wrong signature/hash, truncated asset, invalid origin and nonwritable destination do not replace EXE.
- [ ] Manual check refuses while active input, recording, editors or launcher console are open; saved data preserved.
- [ ] Test manual rollback and automatic rollback after intentional early startup failure in disposable test environment, not by publishing a deliberately broken public update. Test readiness timeout and interrupted replacement recovery.
- [ ] Review logs and resource usage; record Windows version, build SHA, release tag, expected/actual result and pass/fail per test.

## Release gate
Do not mark updater verified until real Windows download, replacement, restart and rollback pass. CI verifies build and automated tests, not live GUI behavior. Signed manifest is not Authenticode. No new feature development until the owner accepts the update test results. Follow the [technical updater guide](V44_1_UPDATE_SYSTEM.md); its original v44.1.0 example is historical.
