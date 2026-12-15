# Roblox Tool — V44.1 updater preview

V44.1 adds a Git-free updater for the installed and portable executables. The existing source repository is public and also hosts signed releases. V43 legacy BAT is unchanged; V44.1 embeds `launcher/engine.bat`. User data remains in the existing V43 schema. V45 remote development remains planned.

## Distribution gate

The public release repository is `irincovictor-cmd/Roblox-tool`. No second repository or personal access token is required. The owner reports that the publisher public key and protected release environment secret are configured; a successful manual signing workflow must confirm they match. No release is published by this source change. Default builds omit the public key and disable online downloads; a release build embeds the configured Ed25519 public key. A protected manual release workflow prepares drafts only. See `docs/V44_1_UPDATE_SYSTEM.md`.

## Verification gate

Previous V44 and original V44.1 Windows CI passed; the same-repository update requires a fresh CI run and live Windows install, signed-update, rollback, offline and macro persistence tests. Do not distribute unfinished development builds as releases. The executables have no Windows Authenticode signature; signed manifests authenticate the update files, not Windows publisher identity.

## Next phase

Complete the updater release bootstrap and live tests, then implement opt-in authenticated V45 remote activation according to `docs/V45_REMOTE_CONTROL_PLAN.md`. Preserve existing smooth mouse movement, timing and image matching behavior.
