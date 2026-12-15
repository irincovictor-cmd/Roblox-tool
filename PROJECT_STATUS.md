# Roblox Tool — V44.1 updater preview

V44.1 adds a Git-free updater for the installed and portable executables. The private development repository stays private. V43 legacy BAT is unchanged; V44.1 embeds `launcher/engine.bat`. User data remains in the existing V43 schema. V45 remote development remains planned.

## Distribution gate

The intended public binary repository is `irincovictor-cmd/Roblox-tool-releases`. It must be created and configured by the owner. No public release or release signing key is provided by this source change. Default builds omit the public key and disable online downloads; a release build embeds the configured Ed25519 public key. A protected manual release workflow prepares drafts only. See `docs/V44_1_UPDATE_SYSTEM.md`.

## Verification gate

Previous V44 Windows CI passed; V44.1 requires its own CI and live Windows install, signed-update, rollback, offline and macro persistence tests. Do not distribute unfinished development builds as releases. The executables have no Windows Authenticode signature; signed manifests authenticate the update files, not Windows publisher identity.

## Next phase

Complete the updater release bootstrap and live tests, then implement opt-in authenticated V45 remote activation according to `docs/V45_REMOTE_CONTROL_PLAN.md`. Preserve existing smooth mouse movement, timing and image matching behavior.
