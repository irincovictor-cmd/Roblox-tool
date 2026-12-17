# Account & Instance Manager — next feature agenda

**Status:** user-requested direction; planned, not implemented. **Date:** December 15, 2026. Implement only after the signed update acceptance gate; before V45 remote control. Exact version to be assigned after updater testing.

## External reference
RoALT is a useful product and technical reference for account grouping, instance tracking, staged batch launches, monitoring, optional previews and recovery. See [docs/ROALT_REFERENCE_RESEARCH.md](ROALT_REFERENCE_RESEARCH.md) for inspected source files, adoption recommendations, licensing constraints and safety cautions. Do not copy its branding or assume its multi-instance mechanism is officially supported by Roblox.

## Goal
One-click add/open another Roblox window, retain saved accounts locally until explicitly removed, and launch accounts individually without intentionally disconnecting games already running. Avoid making users open the full Edge interface repeatedly. A valid session should be reusable; login expiry, MFA, CAPTCHA and platform limitations still require normal user authentication.

## Current verified design
The launcher opens separate Edge user-data directories under %LOCALAPPDATA%\RobloxDualLauncher\EdgeProfiles. Users manually sign in on official Roblox pages. Edge retains session state; launcher account JSON (accounts-edge-v13.json) stores Profile, Name, Username, UserId, NameChecked and PlaceId, not passwords. Identity detection uses the official authenticated user endpoint through the browser. Private-server invitations use separate Windows user encryption. Updating the executable retains these directories. Browser profiles are sensitive and must not be uploaded or shared.

## Proposed user experience
- Accounts tab with saved account cards/list, account name, optional avatar, ready/running/reauthentication/unknown status when verifiable.
- Add account opens official login; on successful login save metadata and retain session automatically. Add multiple accounts sequentially. Each account isolated.
- Launch individual account or selected accounts; focus and close selected game with confirmation; preserve other games by default where Roblox supports this.
- New account/window action can open another official sign-in session if supported. No assumption that Roblox supports concurrent clients or native login per instance.
- Reauthenticate when required. Rename local label, remove account, and explicitly choose whether to delete local browser data. Never silently delete other accounts. Keep existing account and macro libraries; migrate only if needed, with backup.
- Optional arrange windows; no unexpected focus or arrangement changes during ordinary macro playback.

## Authentication feasibility spike
Evaluate three options in this order of evidence, not as implemented functionality:
1. Official native Roblox client sign-in: determine if supported per-window login and concurrent sessions are available. Do not circumvent authentication or platform restrictions.
2. Embedded WebView2 with isolated profile per account and official Roblox login: test whether sign-in, MFA, game launch and logout work; assess platform support and embedded browser compatibility.
3. Existing dedicated Edge profiles as reliable fallback, with a simpler UI and fewer visible browser interactions where supported.

The user suggested saving credentials locally. Design recommendation: retain browser-managed sessions rather than collect raw Roblox passwords. No password capture, cookie extraction/export, custom credential form, bypass of MFA or CAPTCHA, or transmission to a remote device. Windows credential storage is not a justification to collect credentials unnecessarily. Any later change to credential handling requires explicit owner review and platform/security feasibility validation. Never promise permanent login.

## Implementation stages and acceptance
- [ ] Research official supported authentication, game launch and concurrent-client behavior; record limitations and terms.
- [ ] Prototype add-account flow and isolated sessions with test accounts; verify independent logins, MFA, expiry, logout and cancellation.
- [ ] Build account list and per-account launch/focus/close actions. Track only reliably associated windows; label unknown rather than guess.
- [ ] Test incremental launch with an existing game; if not supported, leave it untouched and explain the limitation. No silent process termination; batch restart remains explicitly confirmed.
- [ ] Test deletion and re-add, user-controlled profile cleanup, duplicate account detection, offline state and migration.
- [ ] Confirm accounts and macros survive update/reinstall; no credentials in logs, exports, source, release assets or remote API.
- [ ] Verify resource use, repeated opening, safe close and Windows 10/11 behavior.

## Handoff to V45
Phone control may request a local authorized account launch and receive safe labels/status only. Passwords, cookies, session tokens, private invitations and browser profiles never leave the PC through the remote feature. Existing macros, smooth mouse movement, timing and image behavior remain unchanged.
