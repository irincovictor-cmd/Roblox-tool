# Roblox Tool — Current Project Status

**Updated:** 17 December 2026 (PHT)  
**Repository:** irincovictor-cmd/Roblox-tool  
**Source code reviewed at:** b781290751228e519d185fef69427fb4a68b4393  
**Handoff documentation commits:** fcb8d6fd2e47eb476d9bb4c2474570b000fcc125, 723bef627913c22afce949e1101ff28fc4f5243c, f5b11ef711c57709a765fdcdd7514d07f9498f24

## Current baseline
- V44.1 Go launcher and embedded PowerShell/WinForms engine are in main.
- Root Roblox Tool.bat remains the V43 legacy fallback. launcher/engine.bat is the current V44.1 engine.
- The current source has a signed Git-free updater, but the user's direct development build has no embedded release public key and intentionally cannot update online.
- Current version constant: v44.1.0.
- A v44.1.0 draft exists but predates the startup fix. Do not publish it.
- Startup fix commit e23875e7465126fc8a04b5984ec7f58da2a7ba01 passed Windows CI run 49533499691. The owner previously reported a temporary test EXE displayed the dashboard; full repeated startup regression remains open.
- AI handoff docs were added in fcb8d6fd2e47eb476d9bb4c2474570b000fcc125; project history and cross-links were added in 723bef627913c22afce949e1101ff28fc4f5243. CI run 49553202615 passed for the initial handoff commit. Latest documentation-only commit ccfb3e074fc000dcd2408acbafc15191a7fc1a5f passed Windows CI run 49967426034.
- No Account & Instance Manager implementation yet. Existing account manager remains console-driven.
- V45 remote control is planned, not implemented.

## Immediate priorities
1. Finish startup regression and live signed updater acceptance. See docs/UPDATE_ACCEPTANCE_CHECKLIST.md.
2. Implement Account & Instance Manager after updater acceptance. See docs/ACCOUNT_INSTANCE_MANAGER_PLAN.md.
3. Separate Auto Clicker and Macros UX as requested; current V44.1 UI has a unified Macros workspace.
4. Keep ordinary operation free of unnecessary UAC elevation; never automate UAC approval.
5. Implement V45 remote control only after the above. See docs/V45_REMOTE_CONTROL_PLAN.md.

## Current user-machine observations
- Windows 10 build 19045.6466; Go 1.27.5; Git 2.56.1.
- Current clone: %USERPROFILE%\Downloads\New folder\Roblox-tool.
- A Task Manager screenshot showed CPU 96%, memory 82%, disk active time 99%, GPU 44%. Two Roblox Game Client (2) groups used substantial CPU/RAM. Windows PowerShell (2) showed 5.6% CPU and 106.7 MB; its command line/path has not yet been identified. Do not label it Roblox Tool or malware without inspecting PID, image path and command line.
- The screenshot does not establish disk failure. Resource attribution and disk response-time investigation remain pending.

## Release status
- Signed release draft v44.1.0 exists with four expected assets. It predates the startup fix and must remain unpublished.
- Proposed fresh bootstrap v44.1.1 and subsequent in-app update test v44.2.0 are not yet created.
- The existing release signing configuration was previously reported as set up; verify before use. Never expose the private key.

## Documentation entry points
- AI_HANDOFF.md — read first when another AI takes over.
- docs/KNOWN_ISSUES.md — bug and verification register.
- docs/ROADMAP.md — priority order and future features.
- docs/DEVELOPMENT_WORKFLOW.md — setup, build, CI and release workflow.
- docs/UPDATE_ACCEPTANCE_CHECKLIST.md — startup and updater release gate.
- docs/ACCOUNT_INSTANCE_MANAGER_PLAN.md — next major feature.
- docs/V44_1_UPDATE_SYSTEM.md — updater design and signing instructions.
- docs/V45_REMOTE_CONTROL_PLAN.md — future phone control architecture.
- docs/WINDOWS_SMOKE_TEST.md — Windows acceptance checklist.

## Preservation and security
Keep smooth cursor movement, millisecond timing, image matching/revalidation, recording/replay behavior and macro schema unchanged. Do not silently close Roblox games. Keep accounts, browser sessions, private-server data, macros and screenshots local. Do not collect raw passwords, export cookies, expose signing keys, bypass UAC or disable Windows security. The update manifest signature is not Authenticode. Do not distribute until live Windows acceptance passes.


## Incremental implementation handoff

The owner plans to delegate implementation to Claude in small stages. AI_HANDOFF.md and docs/DEVELOPMENT_WORKFLOW.md now specify the required workflow: inspect current main and local changes, propose a narrow scope and acceptance criteria, implement one stage, test, update docs, report limitations, and stop for owner review before the next major stage.
