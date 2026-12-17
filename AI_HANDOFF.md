# Roblox Tool — AI Project Handoff

**Read this before changing code.** This document is the project handoff for a new AI coding assistant. It summarizes the verified repository architecture, product requirements, development state, known problems, and agreed roadmap.  
**Last reviewed:** 17 December 2026 (PHT)  
**Repository:** https://github.com/irincovictor-cmd/Roblox-tool  
**Default branch:** main  
**Source code reviewed at:** b781290751228e519d185fef69427fb4a68b4393 (subsequent commits add documentation only).  
**Handoff documentation commits:** fcb8d6fd2e47eb476d9bb4c2474570b000fcc125, 723bef627913c22afce949e1101ff28fc4f5243c, and f5b11ef711c57709a765fdcdd7514d07f9498f24

## 1. Instructions for the next AI

1. Fetch the latest main branch before editing. Do not assume this document is newer than the source.
2. Read this file, PROJECT_STATUS.md, docs/KNOWN_ISSUES.md, docs/ROADMAP.md, docs/DEVELOPMENT_WORKFLOW.md, README.md, docs/ROALT_REFERENCE_RESEARCH.md, and the detailed plans linked below.
3. Inspect the actual code before changing behavior. Documentation can be stale; source is authoritative for what currently runs.
4. Keep changes small, testable, and documented. Preserve working behavior and existing user data.
5. Do not add features the owner has not agreed to. The owner prefers simple solutions, fewer steps, and commands given one at a time.
6. Do not change macro timing, cursor movement, image matching/revalidation, action schema, or account data formats as an incidental side effect of unrelated work.
7. Clearly label each statement as implemented, tested, planned, suspected, or unverified. A successful CI build is not proof of live Windows/Roblox behavior.
8. Do not publish releases or change release secrets without the owner's explicit approval.

## 2. What this project is

Roblox Tool is an unofficial Windows desktop utility for managing Roblox Player windows/accounts and running configurable mouse/keyboard/image-conditioned macros. It is not affiliated with Roblox or Macrorify. Use automation only where the relevant Roblox experience permits it.

The product evolved from a collection of BAT/PowerShell launchers into a Go-packaged Windows application. The current V44.1 application embeds a PowerShell/WinForms dashboard and retains the V43 macro engine/data format.

## 3. Source-of-truth map — do not edit the wrong copy

| Path | Role | Guidance |
|---|---|---|
| launcher/engine.bat | Current V44.1 embedded PowerShell + C# dashboard/launcher engine | Main dashboard and engine source. Edit this for V44.1 engine changes. |
| launcher/main.go | Current Go application launcher | Startup, mutex, embedded-engine extraction, dashboard process, updater handoff. |
| launcher/update.go | Current updater integration | Startup/manual update checks, staging, replacement, restart and rollback. |
| common/common.go | Shared Windows helpers | LocalAppData, PowerShell invocation, dialogs, safe file/directory writes. |
| updates/manifest.go | Signed manifest validation | Ed25519 signature, release metadata and payload hash validation. |
| updates/network.go | Update network policy | HTTPS GitHub release retrieval, redirect allowlist and download verification. |
| setup/main.go | Per-user setup and uninstaller | Embeds the portable EXE and icon; creates shortcuts and HKCU uninstall metadata. |
| cmd/release-manifest/main.go | Release signing/key utility | Owner-only release operations; never expose private key material. |
| Build.ps1 | Local Windows build script | Builds portable and setup EXEs; embeds public key only when configured. |
| tests/Check-Engine.ps1 | Static PowerShell parser check | Parses engine sections; does not run the GUI or Roblox. |
| updates/manifest_test.go | Updater unit tests | Version, signature, hash and URL policy tests. |
| Roblox Tool.bat (repository root) | V43 legacy fallback | Retain for existing Git-clone users; not the V44.1 executable engine. |
| docs/ | Plans, release instructions and test checklists | Keep updated with implementation and test evidence. |

**Historical uploads are not the current source:** READ ME FIRST.txt and ROBLOX_CONTROL_PANEL.bat describe an older V23 control panel. START ROBLOX LAUNCHER.bat, MENU TOGGLE TIMER.bat, PC SHUTDOWN TIMER.bat, and the uploaded Handle executables are historical/reference artifacts. Do not replace the current embedded engine with those older BAT files. The uploaded Eula.txt is the Sysinternals Handle license. Current V44.1 source says Handle is downloaded on demand from Microsoft, signature checked, and license acceptance is explicit; do not bundle the uploaded binaries or copy user data into Git.

## 4. Current implementation and architecture

### Launcher and dashboard

- Go module: robloxtool.local/v44; go.mod targets Go 1.23. The owner currently has Go 1.27.5 on the Windows test machine.
- launcher/main.go embeds launcher/engine.bat at build time.
- At runtime, the launcher writes the embedded engine to a hash-versioned folder under %LOCALAPPDATA%\RobloxToolRuntime and starts Windows PowerShell 5.1 in STA mode to create the WinForms dashboard.
- The console is suppressed with CREATE_NO_WINDOW. The startup fix sets HideWindow=false on the dashboard child process so Windows does not hide the first GUI window. Do not remove console suppression or reintroduce forced hiding.
- A startup phase log is written to %LOCALAPPDATA%\RobloxToolRuntime\startup.log. It contains phase names/timestamps, not intended account credentials.
- The launcher has a single-instance mutex and checks the legacy dashboard mutex to avoid starting two input engines.
- Common PowerShell helper processes are normally hidden. The dashboard itself must remain visible.
- The current dashboard navigation contains Play, Windows, Macros, Shutdown, Help and Updates. It has an Always on top checkbox (checked by default).

### Play, accounts and games

- Current account-management UI is still a console workflow launched from the dashboard; it is not yet the planned graphical Account & Instance Manager.
- Account sessions use separate Microsoft Edge user-data profiles under %LOCALAPPDATA%\RobloxDualLauncher\EdgeProfiles. Users sign in through official Roblox pages. Edge manages session cookies.
- accounts-edge-v13.json stores account metadata such as Profile, Name, Username, UserId, NameChecked and PlaceId; it does not store raw passwords.
- The account manager can open the dedicated Edge profile and use official authenticated identity information. MFA/CAPTCHA/expired login may require normal manual user action.
- Public saved games are stored separately in saved-games-v23.json. The Play page supports each account's own saved game, all selected accounts joining one public game, or all selected accounts joining one private server.
- Private-server invitation data is stored separately using Windows-user encryption. Never upload or log it.
- The Windows page detects desktop RobloxPlayerBeta processes and associated game windows in the current Windows session. It offers Refresh games, Focus selected, Arrange now, Minimize all, Close selected (confirmation), and optional arrangement of newly launched games.
- Current new-batch launching can ask for confirmation to disconnect existing Roblox clients. This is not the future per-account incremental Instance Manager. Never silently close a user's existing games.

### Macro and input system

The V44.1 dashboard has a unified Macros workspace. It supports:
- Target all detected running Roblox windows or a selected Roblox window.
- Action types including Image Detect, point click, double-click, right-click, hold mouse, tap/hold key and wait.
- Optional image-match and no-match action branches. The current detector compares a captured fixed region; it is not OCR, full-screen template search, or a complete Macrorify replacement.
- Run once and repeating playback; cycle limit 0 represents infinite cycling in the macro record.
- F6 start/pause/resume; F8 emergency stop and recording stop.
- Record captures supported clicks and keys with press durations and pauses into an action. F6/F8 are not recorded; drags and mouse paths are not captured. Never record passwords.
- Edit/split recordings, reorder actions, multi-select with Ctrl/Shift, Ctrl+A, Ctrl+Up/Down, copy, delete, undo (session-only last 30 list changes), and action thumbnails.
- Edit Layout uses a static desktop preview with draggable click markers and resizable image rectangles. Save commits; Cancel discards; the eye control hides markers temporarily.
- A floating Pause/Stop control appears while playing. Pause releases held input; resume continues from the pending action and rechecks an unsent image-conditioned click where applicable.
- Macro exports are ZIP files containing macro.json and embedded images/thumbnails. Accounts and private-server invitations are not exported.
- Standard Windows SendInput is used for pointer movement; no device emulation or game-specific hooks are used. Do not add game-specific injection or bypass protections.
- Existing macro behavior and millisecond timing are high-priority compatibility constraints. The owner accepts that switching/interacting with other windows during playback is their responsibility; do not add new focus restrictions or mandatory behavior changes without agreement. Inspect the actual executor before modifying focus handling.

Data:
- Macro library: %LOCALAPPDATA%\RobloxDualLauncher\macros-v43.json, schema version 2.
- Backup: macros-v43.json.bak.
- V43 captures/snips: %LOCALAPPDATA%\RobloxDualLauncher\snips-v43.
- First V43 launch copies the latest available older library (starting with macros-v37.json) to macros-v43.json; older libraries remain intact.
- V43 cleanup only removes unreferenced V43-generated PNGs at least 24 hours old after successful save and verification of current and backup macro files. Thumbnail cache is capped at 128 entries.
- The older standalone Auto Clicker points can be imported into a saved macro once. Current V44.1 is a unified Macros workspace, not a separate Auto Clicker page. The owner has asked for Auto Clicker and Macros to be separate features/areas; treat that as a future UX requirement, not an already implemented tab.

### Other utilities and dependencies

- Shutdown scheduling uses a one-time per-user Windows Scheduled Task.
- The older standalone menu/ESC timer exists in legacy workflows; updater guards require legacy timers to be stopped before update. Do not assume an old timer stopped when the dashboard closes.
- Windows 10/11 x64, Windows PowerShell 5.1, WinForms/.NET components, Microsoft Edge and Roblox Player are expected.
- Microsoft Sysinternals Handle is downloaded on demand from Microsoft when required, its signature is checked, and its license is presented. Do not silently accept the license or use an unverified copy.
- Normal installation is per-user at %LOCALAPPDATA%\Programs\Roblox Tool. Setup creates Desktop/Start menu shortcuts and an HKCU uninstall entry; it does not require admin for normal installation. Uninstall removes installed app files/its shortcuts and keeps the account/macro data and shared runtime cache.

## 5. Updater — code exists, live acceptance is incomplete

The updater is implemented in source, but do not claim it is production-verified.

- launcher/update.go checks for a newer signed release at startup and on manual request; the dashboard has auto-check opt-out, Check for updates and Restore previous version.
- updates/manifest.go validates version, repository, fixed asset name, size, SHA-256 and Ed25519 signature.
- updates/network.go uses HTTPS GitHub Releases and a constrained redirect allowlist.
- The update flow stages the executable beside the target, verifies its hash, uses a separate fixed PowerShell helper and .NET File.Replace to preserve a .previous executable, restarts the app, and uses a dashboard Shown readiness marker. Early failure can trigger automatic restoration; manual restore is available.
- Yes/No/Cancel semantics: download/install, skip this version, or remind next launch. Network/verification failures should not prevent normal app startup.
- Manual update/restore must not run while macro playback/recording/editors or launcher console/legacy timer are active; macros are saved first.
- Build.ps1 embeds the publisher public key from RT_UPDATE_PUBLIC_KEY. A direct developer build that omits -X main.releasePublicKey=... has no key and intentionally disables online updates.
- This Ed25519 update signature is not Windows Authenticode; SmartScreen may still warn.

Current release facts:
- Current source constant is v44.1.0.
- An old v44.1.0 draft exists with RobloxTool.exe, RobloxTool-V44.1-Preview-Setup.exe, update.json and SHA256SUMS.txt. **Do not publish it:** its executable predates the startup fix.
- Signing workflow run 49528944564 succeeded for that old draft.
- Startup fix Windows CI run 49533499691 succeeded.
- The AI handoff package was committed in fcb8d6fd2e47eb476d9bb4c2474570b000fcc125; project history and cross-links were added in 723bef627913c22afce949e1101ff28fc4f5243. CI run 49553202615 passed for the initial handoff commit. Documentation-only follow-up runs were triggered; check the repository Actions page for their latest result.
- Proposed next sequence: corrected signed bootstrap v44.1.1, then a real v44.2.0 in-app update/rollback test. These are proposals only; no version bump or new release has been made.
- The owner previously configured RT_UPDATE_PUBLIC_KEY as a GitHub Actions variable and RT_SIGNING_KEY as a secret in the protected release environment. Verify configuration before use. Never ask the owner to paste or upload the private key. Do not regenerate or rotate it casually.

Detailed instructions: docs/V44_1_UPDATE_SYSTEM.md and docs/UPDATE_ACCEPTANCE_CHECKLIST.md.

## 6. Development environment and commands

Owner's Windows test environment as last reported:
- Windows 10 build 19045.6466.
- Go 1.27.5; Git 2.56.1.
- Working clone: %USERPROFILE%\Downloads\New folder\Roblox-tool.
- Go binary is at C:\Program Files\Go\bin; a new CMD session may need PATH refreshed.

The owner commonly uses CMD and sometimes accidentally pastes multiple commands together. Give one command per message/step; say to press Enter before sending the next command.

CMD examples (run separately):
- cd /d "%USERPROFILE%\Downloads\New folder\Roblox-tool"
- git status
- git pull --ff-only
- set "PATH=%PATH%;C:\Program Files\Go\bin"
- go version
- go test ./...
- go vet ./...
- powershell -NoProfile -File tests/Check-Engine.ps1
- go build -trimpath -ldflags "-H=windowsgui" -o RobloxTool.exe ./launcher
- start "" RobloxTool.exe

The direct go build above is a development build without the embedded update public key unless the ldflags include the release key. It is not a signed release installer and cannot test the online updater.

For a full build from PowerShell, run .\Build.ps1 in the repository root. It builds the portable executable and setup executable in dist/, runs go vet, and embeds RT_UPDATE_PUBLIC_KEY if present. CI uses Windows runners, Go 1.23.2, PowerShell parser checks, Build.ps1, go test, SHA-256 generation and artifact upload.

## 7. User requirements and non-negotiable compatibility

- Preserve smooth cursor movement, millisecond timing, image matching/revalidation, recording/replay behavior, and existing macro schema unless a migration is deliberately designed and accepted.
- Do not break existing accounts, Edge sessions, saved games, private-server library, macros, screenshots or settings during update, reinstall, rollback or feature work.
- Normal use should not require administrator rights. Avoid unnecessary UAC prompts by keeping install/update/data under the current user and using least privilege.
- Never auto-click UAC Yes, bypass UAC, lower UAC settings, bypass SmartScreen, change execution policy globally, or silently elevate. If a genuinely privileged Windows operation is needed, explain why and let Windows ask the user.
- Never kill Roblox Player or other game processes without a clear, explicit confirmation for that exact action. The future Instance Manager should launch incrementally and preserve already-running games whenever Roblox supports it.
- Do not collect raw Roblox passwords. Keep official browser-managed sessions isolated. Never export Edge profiles, cookies, tokens, private invitations or credentials.
- Do not upload user macro libraries, captured screenshots, account files, or private server data to GitHub.
- Do not record passwords or sensitive typing in macros.
- Do not introduce new foreground-window restrictions or alter playback timing without owner approval.
- Be transparent about Roblox/game rules and Windows input limitations; no guarantee that synthetic input is accepted by every game.

## 8. Roadmap at a glance

1. Finish startup regression and signed updater end-to-end acceptance. Do not publish the stale v44.1.0 draft.
2. Implement the Account & Instance Manager: graphical account list, official sign-in/session reuse, isolated accounts, per-account launch/focus/close, incremental launch, and safe preservation of existing games.
3. Refine the separate Auto Clicker and Macros UX as explicitly requested, without changing macro playback semantics.
4. Keep normal operations UAC-free; retain manual Windows approval only when genuinely required.
5. Implement V45 phone remote control only after the updater and Instance Manager are stable. Existing plan is docs/V45_REMOTE_CONTROL_PLAN.md.

See docs/PROJECT_HISTORY.md for version evolution, docs/ROADMAP.md for priorities, and docs/KNOWN_ISSUES.md for the verification register.

## 9. Current test philosophy

Static PowerShell parsing, Go tests, Go vet and Windows CI are necessary but not sufficient. Actual Windows tests must cover startup, installer, uninstall, account/session preservation, real Roblox windows, harmless macro playback, F6/F8, image capture/matching, update replacement, restart and rollback. Record OS build, exact executable hash, test steps, expected result, actual result and pass/fail.

Never mark a feature complete solely because code compiles or a CI workflow passes.


## 10. Incremental implementation handoff for Claude or another coding AI

The owner intends to delegate implementation in small, reviewable stages. Do not attempt the entire roadmap in one large change.

For each stage:
1. Pull the latest main branch and inspect git status before editing. Never overwrite uncommitted owner changes.
2. Read this handoff and the exact feature plan, known issues, relevant source files, tests and recent history.
3. State the proposed scope, files likely to change, dependencies, risks and acceptance criteria before making edits.
4. Implement only the smallest useful stage. Preserve current working features and existing data formats unless a migration is explicitly designed, backed up and approved.
5. Add or update automated tests and static checks. Run the relevant build and tests; report what they do not cover.
6. Update the relevant plan, known-issue register, project status and changelog. Distinguish planned, implemented, CI-tested and owner-verified behavior.
7. Provide a concise summary, exact test results, remaining risks and a manual Windows acceptance checklist. Stop and wait for owner review before moving to the next major stage.

Do not silently publish releases, change GitHub secrets/permissions, rotate signing keys, force-push, alter branch protection, or delete user data. Do not claim a feature is complete based on code generation alone.

Recommended order remains: (1) startup and signed-updater acceptance; (2) account UI/authentication feasibility; (3) instance tracking; (4) individual window controls; (5) isolated multi-instance compatibility prototype; (6) batch launching; (7) layouts; (8) optional previews/monitoring; (9) opt-in recovery; (10) V45 remote control. See docs/ROADMAP.md and docs/ROALT_REFERENCE_RESEARCH.md for the detailed rationale.
