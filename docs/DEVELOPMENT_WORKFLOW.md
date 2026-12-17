# Roblox Tool — Development Workflow and Release Operations

**Last reviewed:** 17 December 2026 (PHT)

## 1. Repository and current environment

Repository: https://github.com/irincovictor-cmd/Roblox-tool  
Branch: main  
Source-code baseline reviewed: b781290751228e519d185fef69427fb4a68b4393 (later commits through ccfb3e074fc000dcd2408acbafc15191a7fc1a5f are documentation-only).

Owner's Windows test environment:
- Windows 10 build 19045.6466.
- Go 1.27.5; Git 2.56.1.
- Clone path: %USERPROFILE%\Downloads\New folder\Roblox-tool.
- Go is installed at C:\Program Files\Go\bin.

The owner often pastes commands together accidentally. Give one command at a time, explicitly say to press Enter, wait for the result, then send the next command. Avoid long chained CMD/PowerShell commands.

## 2. Get the latest source

In CMD, run each line separately:

    cd /d "%USERPROFILE%\Downloads\New folder\Roblox-tool"
    git status
    git pull --ff-only

If Go is not found in a new CMD session:

    set "PATH=%PATH%;C:\Program Files\Go\bin"
    go version

Do not overwrite local changes without inspecting git status and diff first.

## 3. Validate and build

From repository root:

    go test ./...
    go vet ./...
    powershell -NoProfile -File tests/Check-Engine.ps1

The PowerShell script parses the PowerShell sections in both root Roblox Tool.bat and launcher/engine.bat. It does not launch the dashboard.

Direct development build in CMD:

    go build -trimpath -ldflags "-H=windowsgui" -o RobloxTool.exe ./launcher

Then:

    start "" RobloxTool.exe

Important: the direct command does not inject main.releasePublicKey. It creates a development executable with online updates disabled by design. It is not a signed release installer.

Full build from PowerShell:

    .\Build.ps1

Build.ps1 builds the portable launcher and installer in dist/, runs go vet, and embeds the public publisher key only if RT_UPDATE_PUBLIC_KEY is present and valid. Never print private signing material.

## 4. CI

.github/workflows/windows-build.yml:
- Runs on push to main, pull request and manual dispatch.
- Windows runner, Go 1.23.2.
- Parses embedded PowerShell without executing the GUI.
- Runs Build.ps1 and go test ./....
- Produces SHA-256 checksums and uploads unsigned preview EXE artifacts.

Latest verified Windows CI run at handoff: 49967426034 (success, documentation-only commit ccfb3e074fc000dcd2408acbafc15191a7fc1a5f). Startup fix run 49533499691 also succeeded. These runs do not constitute live Roblox/GUI acceptance.

## 5. Signed release workflow

.github/workflows/draft-release.yml:
- Manual workflow_dispatch only, main branch only.
- Requires an exact numeric version matching launcher/update.go.
- Uses GitHub Actions variable RT_UPDATE_PUBLIC_KEY.
- Uses RT_SIGNING_KEY secret in the release environment.
- Protected environment is named release; approval should be reviewed before use.
- Builds/tests, signs update.json, generates checksums and creates a GitHub draft. It does not publish automatically.

Current release state:
- v44.1.0 is a draft with RobloxTool.exe, RobloxTool-V44.1-Preview-Setup.exe, update.json and SHA256SUMS.txt.
- It predates the startup fix. Do not publish.
- Proposed corrected bootstrap: v44.1.1.
- Proposed actual in-app update test: v44.2.0.
- No version bump/new draft has been made for these proposed versions.

The owner previously configured the publisher public key variable and release signing secret. Verify configuration before running the workflow. Do not ask for the private key, include it in the repo, print it in logs or regenerate it casually. The same key should sign subsequent releases unless a deliberate rotation plan is approved. A signing key loss/rotation requires a new trusted bootstrap build.

## 6. Windows acceptance

Use docs/WINDOWS_SMOKE_TEST.md and docs/UPDATE_ACCEPTANCE_CHECKLIST.md. Test with backed-up user data and harmless actions. At minimum:
- Startup and close/reopen; no duplicate dashboard.
- Roblox already open; no unintended game termination.
- Accounts, Edge sessions, saved games, private-server data and macros preserved.
- Macro run once/repeat, image capture/match, record, F6/F8, pause/resume and held-input release.
- Install, shortcuts, uninstaller and user-data preservation.
- Signed update, restart, backup and rollback for installed and portable EXEs.
- PowerShell process identity and performance under normal use.

Record OS build, exact EXE hash, test case, expected result, actual result and pass/fail.

## 7. GitHub write discipline

- Fetch latest main SHA before creating a commit.
- Create documentation/source changes as a reviewable commit with a descriptive message.
- Update README, PROJECT_STATUS, CHANGELOG and relevant docs when behavior changes.
- Never force-push or overwrite concurrent changes. Use expected SHA / fast-forward checks.
- Do not publish GitHub Releases, alter secrets, rotate signing keys, or change branch protection without owner approval.
- Last GitHub API check reported main branch protection disabled. Review branch protection and required CI before wider public distribution.

## 8. Sensitive data and security

Never commit, upload or log:
- %LOCALAPPDATA%\RobloxDualLauncher or any EdgeProfiles folder.
- accounts-edge-v13.json, browser cookies, session tokens or raw passwords.
- Private-server invitations or encryption material.
- User macros, recorded keystrokes, screenshots/snips or personal data.
- The private Ed25519 signing key or RT_SIGNING_KEY value.
- User-specific logs containing credentials.

The public Ed25519 key is not secret, but private key material is. Update manifests are not Windows Authenticode signatures. Do not instruct users to disable SmartScreen, UAC, Defender, execution policy or other security controls.

## 9. Documentation discipline

When a bug is reported, record:
- Exact app version and commit.
- Windows build and relevant process/window state.
- Exact steps and expected vs actual result.
- Screenshot/log evidence with private data removed.
- Whether the issue is reproduced, fixed in source, CI-tested, or live-tested.

Do not mark a bug fixed merely because code was changed. Update docs/KNOWN_ISSUES.md after test evidence exists.


## 10. Incremental AI-assisted implementation

The owner plans to use Claude or another coding AI to implement the roadmap gradually. Work on one small, reviewable stage at a time; do not combine the updater, account manager, multi-instance engine, previews, monitoring and remote control into one change.

Before each stage, inspect latest main, git status/diff, relevant source and tests, AI_HANDOFF.md, docs/ROADMAP.md, docs/KNOWN_ISSUES.md and the feature-specific plan. Propose scope and acceptance criteria first. Preserve macro timing, smooth pointer movement, image matching/revalidation, recording/replay, account sessions, private-server data and existing macros. Add tests, run build/static checks, update documentation, and report manual Windows checks still required. Stop for owner review between major stages.

Do not publish releases, alter secrets, rotate signing keys, force-push, change repository security settings, silently close Roblox clients or delete user data without explicit owner approval. A CI pass is not proof of live Roblox compatibility.
