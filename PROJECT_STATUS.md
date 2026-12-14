# Roblox Tool — V44 Preview baseline

V43 resource improvements are preserved in the root BAT and the V44 embedded engine. V44 is the executable source baseline for future work. V42 history is retained. The legacy Git-clone BAT is deliberately V43; V44 source is in `launcher/`, `common/`, and `setup/`. The installer and portable editions are updated by replacing the executable or running a newer setup, not using the Git updater.

## Verification

- V43/V44 archives passed ZIP integrity checks.
- Windows amd64 portable launcher and installer rebuilt on Linux with Go 1.23.2. Both SHA-256 hashes exactly matched the original uploaded V44 binaries. Windows-target Go vet passed.
- Windows PowerShell syntax checks and Windows build are defined in CI. A successful CI run is not equivalent to a live GUI test.
- Windows setup, uninstall, shortcuts, actual macro replay, launcher operation, RAM and cleanup behavior still require manual testing. See `docs/WINDOWS_SMOKE_TEST.md`.
- No personal data, third-party Handle binaries, generated executables or ZIPs are committed. Executables are unsigned; CI artifacts are not signed releases.

## Decisions

Retain smooth cursor movement, millisecond settings, image matching and window-switch behavior. V43 uses `macros-v43.json` and `snips-v43` with conservative cleanup. V44 shares that schema. Keep V42 history recoverable.

## Next development gate

V45 remote activation is planned, not implemented. Complete Windows smoke tests first, then begin the opt-in, authenticated remote activation MVP described in `docs/V45_REMOTE_CONTROL_PLAN.md`. Do not expose a public command listener or add arbitrary command execution.
