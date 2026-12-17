# Roblox Tool — Product Roadmap

**Last reviewed:** 15 December 2026 (PHT)  
The order below reflects the owner's priorities. A planned item is not implemented until code and acceptance tests exist.

## Priority 0 — Finish the V44.1 startup and release gate

**Goal:** establish a reliable corrected V44.1 bootstrap before adding major features.

- Complete startup regression for the HideWindow fix.
- Verify opening/closing while Roblox is already running.
- Confirm no duplicate input engine, no unexpected Roblox termination and no routine console.
- Verify accounts, saved games, private-server data, macros, screenshots and settings survive setup/update/uninstall.
- Inspect the launcher cleanup path and the existing new-batch disconnect confirmation.
- Keep the old v44.1.0 draft unpublished because its executable predates the startup fix.

Acceptance: all relevant Windows smoke tests pass and are recorded; CI success alone is insufficient.

## Priority 1 — Complete and enable the signed automatic updater

**Goal:** users can receive new versions without manually downloading a replacement EXE for each update.

Already implemented in source:
- Startup and manual release checks.
- Signed Ed25519 manifest verification.
- SHA-256 and payload-size validation.
- HTTPS GitHub Releases download with constrained redirect policy.
- Yes / No / Cancel update choice.
- Skip-version and startup auto-check opt-out.
- Staged replacement, .previous backup, restart and readiness signal.
- Automatic rollback attempt and manual Restore previous version.

Still required:
1. Corrected bootstrap release, proposed v44.1.1, built from startup-fixed main with the existing public key embedded.
2. Test setup and portable versions on Windows.
3. Prepare proposed v44.2.0 as an actual in-app update target.
4. Test successful replacement/restart and verify user data and running Roblox games remain untouched.
5. Test No (skip), Cancel (remind later), manual check, auto-check opt-out, offline/network errors, wrong signature, tampered/truncated file, invalid redirect, unwritable target, manual restore and automatic rollback.
6. Confirm installed and portable executable paths separately.
7. Publish only after all acceptance checks and explicit owner approval.

Do not regenerate the signing key just to create a new release. Never expose the private key.

## Priority 2 — Account & Instance Manager overhaul

**Goal:** manage multiple Roblox accounts and game instances from the dashboard, without repeatedly navigating the console or disconnecting other running games.

### Desired interface
- Dedicated Accounts & Instances page.
- Account cards/list with safe label, username, optional avatar, session state and running status when verifiable.
- Add account opens the official Roblox login flow in an isolated profile.
- Save browser-managed session locally after normal sign-in; request reauthentication when it expires.
- Rename account label, refresh status, launch, focus and close selected account/instance.
- Launch one account or selected accounts incrementally.
- Keep existing Roblox game windows running when launching another account wherever Roblox supports it.
- Confirmation for destructive close/reset actions, scoped to the exact selected instance.
- Optional window arrangement without unexpected changes during macro playback.

### Authentication feasibility research
Evaluate:
1. Official native Roblox client sign-in and whether per-instance authentication/concurrent clients are supported.
2. WebView2 with an isolated user-data directory per account and official sign-in.
3. Existing dedicated Edge profiles as the fallback.

Do not assume concurrent Roblox desktop clients are supported. Do not bypass platform limits, MFA, CAPTCHA or normal login. Do not collect raw Roblox passwords or extract/export cookies. Edge/browser profiles are sensitive and must stay local.

### Implementation sequence
- Research and document official authentication/client constraints.
- Prototype with test accounts and isolated profiles.
- Build account list, safe session status and add/reauth/remove flows.
- Build one-account launch/focus/close and test with another game already running.
- Add multi-select launch only after incremental launch works reliably.
- Test expired session, MFA, cancellation, offline state, duplicate account, profile deletion and app update.
- Replace batch-reset assumptions with per-instance process/window association. Never guess which window belongs to an account; show Unknown if mapping cannot be verified.

Acceptance: independent sessions are proven; one launch does not silently close unrelated Roblox processes; accounts and macros survive upgrades; no credential material appears in logs or remote API.

Detailed plan: docs/ACCOUNT_INSTANCE_MANAGER_PLAN.md. External product/technical reference: docs/ROALT_REFERENCE_RESEARCH.md. Treat its features as inspiration, not implemented requirements; validate any multi-instance technique separately.

## Priority 3 — Separate Auto Clicker and Macros UX

The current V44.1 interface uses a unified Macros workspace and imports older standalone Auto Clicker points into a saved macro once. The owner has asked to keep Auto Clicker and Macros as separate features/areas.

Before implementing:
- Confirm the exact agreed Auto Clicker controls and how it should differ from a macro.
- Reuse shared, tested input primitives where possible, but keep separate UI/workflows.
- Preserve current macro schema and playback behavior.
- Keep per-action image capture/verification and editable time units where applicable.
- Keep click marker/circle movable and the Always on top control.
- Do not silently merge the two experiences again.

## Priority 4 — Normal operation without unnecessary UAC

This is a usability requirement, not a UAC-bypass feature.

- Normal install, update, startup, macro, account and instance operations should run as the current user.
- Use current-user folders, registry keys and scheduled tasks.
- Do not change UAC policy, automate secure-desktop clicks, suppress Windows security dialogs or silently elevate.
- If an operation genuinely needs administrator rights, explain the exact reason and let Windows request approval.

## Priority 5 — V45 phone remote control

Implement only after the signed updater and Account & Instance Manager are stable.

Planned direction:
- Optional, disabled-by-default Go agent in the signed-in Windows user session.
- Responsive phone browser dashboard.
- Private HTTPS over Tailscale initially; no public listener, router port-forwarding or plaintext fallback.
- Local one-time pairing approval, authenticated sessions, revocation, rate limits, audit logs and current-user IPC.
- Open the desktop dashboard; later expose safe macro controls and status.
- Show safe account labels/status only. Never expose passwords, browser cookies, session tokens, private-server invitations or browser profiles.
- Remote macro commands require acknowledgements and actual state feedback. Local F8 remains the emergency stop.
- No macro restart on agent reconnect; no arbitrary shell/PowerShell command endpoint.
- No remote control while Windows is locked; do not wake/power on the PC in V45.

Detailed design and threat model: docs/V45_REMOTE_CONTROL_PLAN.md.

## Later ideas — not current commitments

The V45 plan lists optional future V46 items such as desktop preview, notifications, multiple-device dashboard and confirmed shutdown controls. Wake-on-LAN is a later feasibility question. Do not start these before the earlier priorities are accepted.
