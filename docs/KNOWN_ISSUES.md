# Roblox Tool — Known Issues and Verification Register

**Last reviewed:** 15 December 2026 (PHT)  
This register separates confirmed observations from suspected causes. Update status only when there is new test evidence.

## Status definitions
- **Open:** needs investigation or implementation.
- **Fix committed / regression pending:** source change exists but full acceptance is incomplete.
- **Unverified:** code exists but live behavior has not been proven.
- **Planned:** not implemented.
- **Historical:** reported in an earlier version; current reproduction is unknown.

## K-01 — V44.1 dashboard startup / invisible GUI

**Status:** Fix committed; full regression pending.  
**Severity:** High (blocks reliable distribution).

Observed problem: the launcher could start a background PowerShell/dashboard process while the WinForms dashboard was not visible. The user saw duplicate/already-open behavior during troubleshooting. Terminating a verified stale tool process did not, by itself, establish the root cause. Roblox Player must not be killed as a troubleshooting shortcut.

Fix committed in e23875e7465126fc8a04b5984ec7f58da2a7ba01:
- Keep CREATE_NO_WINDOW to suppress the console.
- Set HideWindow=false for the dashboard PowerShell child, because forcing SW_HIDE may hide the first GUI window.
- Add startup phase logging to %LOCALAPPDATA%\RobloxToolRuntime\startup.log.

Windows CI run 49533499691 passed. The owner previously reported that a temporary executable built from the corrected source displayed the dashboard. A later fresh-clone build was launched, but its final display result was not explicitly confirmed in the latest conversation.

Next checks:
- Close/reopen the dashboard three times.
- Verify no duplicate input engine and no visible routine console.
- Start Roblox first; then open the tool and verify game windows remain open.
- Close the tool while Roblox is running; Roblox must remain open.
- Inspect startup.log if it fails. Record exact phase reached and Windows error.
- Test duplicate launch handling and recovery without killing unrelated processes.

## K-02 — Signed updater has not passed a real Windows update cycle

**Status:** Core implementation exists; live acceptance unverified.  
**Severity:** Critical release gate.

The source includes startup/manual checks, signed manifest verification, SHA-256 and size validation, a constrained GitHub release download, atomic replacement, previous-version backup, restart, readiness marker and rollback paths.

The user's current direct Go development build omitted the release key injection. Such a build intentionally has online updates disabled. Do not interpret that as updater failure.

A v44.1.0 GitHub draft exists, but its EXE predates the startup fix. Do not publish it. The previous signing workflow succeeded, but this does not prove the current corrected executable or the live replacement flow works.

Next steps:
1. Finish K-01 regression.
2. Prepare a fresh corrected signed bootstrap (proposed v44.1.1) using the existing signing key.
3. Test setup and portable builds on Windows.
4. Prepare a second test release (proposed v44.2.0) and verify Yes / No / Cancel, manual check, opt-out, restart, backup, manual restore, automatic rollback and failure cases.
5. Publish only after owner approval.

See docs/V44_1_UPDATE_SYSTEM.md and docs/UPDATE_ACCEPTANCE_CHECKLIST.md.

## K-03 — Account management is still console-driven; no full Instance Manager

**Status:** Planned feature.  
**Severity:** High product priority.

Current behavior:
- Dashboard account list reads accounts-edge-v13.json.
- Separate Edge profiles retain browser-managed sign-in sessions.
- Manage Accounts opens an interactive console; it is not a complete graphical account manager.
- The Play workflow can select accounts and launch a batch.
- A new batch can ask to disconnect existing Roblox Player processes. The current batch-reset path can close windows and eventually terminate remaining Roblox processes after the explicit batch confirmation.

Desired behavior:
- Add a graphical Account & Instance Manager.
- Add/re-authenticate accounts through official Roblox login in isolated sessions.
- Reuse browser-managed sessions; do not collect raw passwords or export cookies.
- Launch one selected account at a time or selected accounts incrementally.
- Focus/close a selected game instance without affecting other instances.
- Preserve existing games by default; ask before any destructive batch reset.
- Do not promise simultaneous native Roblox clients until tested and confirmed supported.

See docs/ACCOUNT_INSTANCE_MANAGER_PLAN.md and docs/ROADMAP.md.

## K-04 — Roblox in-game clicks historically did not register reliably

**Status:** Historical report; current Windows/Roblox confirmation pending.  
**Severity:** High if reproduced.

The owner reported that Auto Clicker and Macro clicks worked on Windows controls but did not register inside Roblox games; the pointer did not change to a clickable hand even after longer click durations/delays.

Prior mitigations:
- V33 added a 100 ms cursor-settling interval, temporary marker hiding, improved error reporting, time-unit selectors (ms/sec/min/hr), and 1,000 ms defaults for click, wait and pass delay. Existing timings were retained.
- V34 replaced SetCursorPos teleportation with standard Windows SendInput pointer movement and retained the 100 ms settling interval.
- Current source uses standard Win32 input; no device emulation or game-specific injection.

The current Help page says Roblox must not run as administrator and its window must be visible. This is a diagnostic requirement, not proof of a fix.

Next checks:
- Test a harmless permitted click target in a Roblox experience.
- Verify Roblox and Roblox Tool run at the same integrity level (normally standard user).
- Record exact action type, coordinates, click duration, window size, focus and whether Windows controls still respond.
- Do not add drivers, device emulation, game-specific hooks or anti-cheat bypasses.

## K-05 — Image capture overlay / capture flow

**Status:** Historical report; current reproduction and fix status unknown.  
**Severity:** Medium.

The owner previously reported that the capture UI/overlay did not appear. Current V44.1 source contains image-region capture and Edit Layout features, but no current test evidence establishes whether the earlier issue is fixed.

Next checks:
- Reproduce on the current V44.1 build.
- Record which action/editor and button was used, whether a selection overlay appears, and any startup/runtime message.
- Verify capture permissions, display scaling, multi-monitor virtual desktop bounds and whether the overlay is behind another window.
- Do not change image matching or saved region coordinates without a regression test.

## K-06 — Task Manager showed high resource utilization; PowerShell identity unknown

**Status:** Diagnostic pending; not confirmed to be a Roblox Tool defect or malware.  
**Severity:** Medium / performance investigation.

In the owner's 15 December 2026 Task Manager screenshot:
- CPU 96%, memory 82%, disk active time 99%, GPU 44%.
- Two displayed Roblox Game Client (2) groups were consuming substantial CPU and memory (one row about 34.8% CPU / 1,574 MB; another about 28.8% CPU / 1,229 MB).
- Windows PowerShell (2) showed about 5.6% CPU / 106.7 MB.
- Microsoft Edge, Edge subprocesses, Microsoft Defender, SysMain and normal Windows components were also present.

Interpretation:
- The machine was heavily loaded at the time.
- The screenshot does not identify the PowerShell command line or executable path. It may be Roblox Tool's dashboard/launcher or another script, but that is not confirmed.
- 99% disk active time with a low displayed transfer rate does not by itself prove a failing drive or identify the process causing it.
- No obviously malicious process was established from this screenshot.

Next checks:
1. Expand Windows PowerShell (2) in Task Manager and inspect both process entries.
2. In Details, enable Command line and Image path name columns; inspect PID, path and parent process.
3. Compare those PIDs with the Roblox Tool launcher/dashboard process tree.
4. Use Resource Monitor or Task Manager Performance to identify which disk and process is responsible; inspect response time and queue.
5. Do not terminate a process until its identity and role are known.

## K-07 — UAC permission prompt request

**Status:** Product requirement clarified; not a feature to bypass Windows security.

The owner initially asked whether the tool could automatically click the Windows UAC “Do you want to allow this app to make changes to your device?” Yes button.

Agreed safe direction:
- Do not automate the UAC Yes click or bypass the secure desktop.
- Avoid elevation for normal install, startup, macro playback, account management and updater operations.
- Keep app files and data in current-user writable locations.
- If a genuinely privileged operation is necessary, explain why and let the user approve it through Windows.

Per-user setup is already designed not to require administrator rights. Revisit any operation that unexpectedly triggers UAC.

## K-08 — Existing Roblox processes and legacy timer lifecycle

**Status:** Behavior exists; safer incremental manager is planned.

The Play workflow's explicit new-batch confirmation can disconnect currently running Roblox clients. The launcher has process cleanup code for batch launch. Preserve this behavior only where the user explicitly confirms the destructive batch action; never reuse it for ordinary per-account launch.

Legacy ESC/menu timer processes may be separate from the dashboard. The updater checks for an old timer before replacing the executable. Make timer state visible and avoid leaving orphaned timers after close/update.

## K-09 — Live Windows test coverage remains incomplete

**Status:** Open verification gap.

CI performs PowerShell parser checks, Windows builds, Go tests and artifact checksum generation. It does not validate real Roblox input, WinForms behavior on the owner's machine, Edge sign-in, game-window handling, installer/uninstaller behavior, update replacement or rollback.

Required live test coverage is tracked in docs/WINDOWS_SMOKE_TEST.md and docs/UPDATE_ACCEPTANCE_CHECKLIST.md.

## K-10 — Repository release hardening

**Status:** Recommended operational improvement.

At the last repository API check, main was reported with branch protection disabled. The release workflow has a protected release environment, but the branch itself should also be reviewed for required CI checks and review protection before wider distribution. Do not change repository settings without owner approval.
