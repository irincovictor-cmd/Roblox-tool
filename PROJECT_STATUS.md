# Roblox Tool — release gate and development agenda

Updated December 15, 2026 (PHT).

## Current baseline
- V43 BAT remains available. V44.1 embeds the V43-based engine and retains the macro schema.
- Public source and release repository: irincovictor-cmd/Roblox-tool.
- Signing workflow run 49528944564 succeeded; the v44.1.0 draft contains all four expected assets. **Do not publish this old draft:** its executable predates the startup fix.
- Startup fix commit e23875e7465126fc8a04b5984ec7f58da2a7ba01: retain CREATE_NO_WINDOW but disable HideWindow for dashboard child; add startup-stage log. Windows CI run 49533499691 passed. Owner reported the locally compiled unsigned-for-updates test dashboard appeared. Full regression testing remains open.

## Ordered agenda
1. Current priority: complete startup regression and real signed automatic-update testing. See [release acceptance checklist](docs/UPDATE_ACCEPTANCE_CHECKLIST.md). Proposed fresh bootstrap v44.1.1, then v44.2.0 test update; no version bump or release creation performed by this documentation change.
2. Next feature: [Account & Instance Manager overhaul](docs/ACCOUNT_INSTANCE_MANAGER_PLAN.md). Investigate native sign-in or embedded official sign-in; maintain session isolation and avoid collecting passwords. Incremental launches must preserve existing games where supported. No implementation yet.
3. Then V45 opt-in authenticated phone/remote control: [remote plan](docs/V45_REMOTE_CONTROL_PLAN.md). Keep authentication local and never expose browser cookies or credentials remotely.

## Preservation and security
Keep smooth cursor motion, millisecond timing, image matching, macro schema and ordinary local input behavior unchanged. Do not require closing Roblox games to open or update the tool. Never commit signing keys, browser profiles, passwords, session tokens, private server invitations or personal account data. Signed update manifests are not Windows Authenticode. Do not distribute before the live Windows acceptance gate passes.
