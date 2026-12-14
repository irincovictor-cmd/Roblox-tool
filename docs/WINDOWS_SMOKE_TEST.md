# Windows smoke test — V44 Preview

Status: manual checks pending. Run on a Windows 10/11 x64 test machine with backed-up local data. Do not test with sensitive recordings or unattended games. Test automation only where permitted. Never disable security controls to run unsigned binaries.

- [ ] Verify executable hash against its matching build manifest; open portable EXE and confirm dashboard opens without visible PowerShell console.
- [ ] Install per-user with standard account; verify Desktop/Start shortcuts and Installed Apps entry; check normal launch and error messages.
- [ ] Confirm existing accounts, saved games and private-server library are retained. Open Manage Accounts while a game is running: no disconnect prompt or closure. Confirm a new batch prompts before disconnecting games.
- [ ] Back up local macro data, then test first-launch V43 migration, recording and edit layout; verify older macro library stays intact. Test rollback using separate libraries.
- [ ] Verify cache limit and memory over repeated macro switches, thumbnail scrolling and capture replacement. Record idle and peak RAM/CPU; compare V42/V44 under equivalent workload.
- [ ] In a disposable test profile, verify normal shutdown removes only unreferenced V43 PNGs older than 24 hours and retains current/backup references and older screenshot directories. Test invalid configuration and failed save; cleanup must not proceed unsafely.
- [ ] Test macro playback, F6/F8, image capture/match, smooth cursor travel, pause/resume and recording; verify behavior matches V43. Test with harmless target application first.
- [ ] Test updating by replacing portable EXE / running setup; confirm saved data remains. Check root V43 BAT remains runnable from a Git clone.
- [ ] Uninstall and verify only installed program files and its own shortcuts are removed; local data remains.
- [ ] Record OS build, Go version, executable SHA-256, test results and any failures. Resolve blocking defects before starting remote activation MVP.
