# Roblox Tool — V45 Remote Control Development Plan

**Status:** Proposed / approved direction; implementation not started  
**Document date:** December 15, 2026 (PHT)  
**Repository:** [irincovictor-cmd/Roblox-tool](https://github.com/irincovictor-cmd/Roblox-tool) (public)  
**Prior verified repository baseline:** V42 Preview, commit `702ce25f2035ec090551a3ce7ad7067a0abd3e8c` (preserved in history)  
**Source baseline for development:** V44 Preview (includes V43 improvements); Windows runtime validation pending.

**Agenda update (December 15, 2026):** Complete the [signed update acceptance gate](UPDATE_ACCEPTANCE_CHECKLIST.md), then the [Account & Instance Manager overhaul](ACCOUNT_INSTANCE_MANAGER_PLAN.md) before implementing remote control. This takes precedence over the original sequence below. See PROJECT_STATUS.md for live verification status; older baseline statements in this plan are historical.

## 1. Purpose and scope

Allow an authorized phone to open and control Roblox Tool on the user's Windows PC or laptop, using the same Wi-Fi network or mobile data while away from home. Provide a responsive browser-based dashboard rather than requiring a dedicated Android application. Keep remote access optional, lightweight and disabled until the user explicitly enables it.

The PC must be awake and connected. The tool must run within the signed-in user's interactive Windows session; macro execution normally requires an unlocked desktop with visible target applications. Remote activation opens Roblox Tool, not the computer itself. Waking or powering on a machine is not part of V45.

This is a development specification, not a claim that remote functionality already exists. Use automation only where permitted.

## 2. Baseline and design decisions

| Version | Scope | Current status |
|---|---|---|
| V42 | Macro recorder, editing and portable BAT | Published on main |
| V43 | Lazy thumbnail loading, 128-entry cache, conservative screenshot cleanup, separate macro schema | Legacy BAT source baseline; Windows execution pending |
| V44 | Go executable, installer, hidden dashboard startup, fewer prompts | Executable source baseline; Windows execution pending |
| V45 | Optional remote agent and phone dashboard | Planned |
| V46 | Expanded monitoring and notifications | Proposed future work |
| V47 | Optional Wake-on-LAN / device management | Proposed future work |

### Preserve existing behavior

- Keep smooth cursor travel, millisecond settings, image matching and recording/replay behavior unchanged.
- Do not add new window-focus restrictions or mandatory image revalidation to ordinary macros. The user accepts that interacting with the desktop during playback may cause unintended input.
- Retain `macros-v43.json` (schema 2), legacy migration, the cache and screenshot retention rules unless a future schema change is demonstrably needed.
- Keep normal startup one-click. Avoid routine confirmation dialogs; retain explicit pairing, license acceptance, security approvals and confirmations for disconnecting games or other destructive actions.
- Local use must continue to work with remote control off, without internet and without installing a VPN (subject to existing game-launch dependencies).

## 3. Proposed architecture

```mermaid
flowchart TD
    P[Phone browser] -->|Private HTTPS| T[Tailscale private network]
    P -.->|Optional secured LAN access| A
    T --> A[RemoteAgent.exe - signed-in Windows user]
    A -->|Fixed executable path| L[RobloxTool.exe]
    A <-->|Authenticated local IPC| E[Existing PowerShell / WinForms engine]
    L -->|Embedded runtime| E
    E --> D[Local accounts and macros]
    A --> M[On-demand system status]
```

**V44 source alignment:** the existing source archive contains `launcher/main.go`, `launcher/engine.bat`, `common/common.go`, `setup/main.go`, `setup/RobloxTool.ico`, `go.mod` and `Build.ps1`. The launcher embeds the BAT, extracts it to a hash-versioned directory in `%LOCALAPPDATA%\RobloxToolRuntime`, then starts Windows PowerShell 5.1 with no visible console. The engine stores user data under `%LOCALAPPDATA%\RobloxDualLauncher`. V44's installed or portable executable updates by replacing the executable or running a newer setup, not by Git pull inside the app.

**Proposed new components** (final names subject to implementation):

```text
Roblox-tool/
  launcher/                 # existing Go launcher and embedded engine
  common/                   # existing Windows utilities
  setup/                    # installer / uninstaller
  remote/agent/             # lightweight Go process, no browser engine
  remote/protocol/          # command types, validation, version negotiation
  remote/web/               # embedded responsive HTML/CSS/JS
  tests/                    # Go tests and Windows smoke test checklist
  docs/                     # remote plan, threat model, usage and test notes
  Build.ps1
```

No rewrite of the existing macro engine is needed initially. Add a narrow command interface into the running dashboard and dispatch UI actions on its WinForms UI thread. The remote agent must not directly edit active macro files, send blind hotkeys, or start arbitrary scripts. Use a Windows named pipe with an explicit current-user/session access policy and authenticated handshake (implementation to be validated). Keep one agent and one controllable dashboard per Windows user/session; detect version mismatches and return a clear error rather than starting duplicate instances.

## 4. Connectivity options

| Mode | Approach | Prerequisites |
|---|---|---|
| Same Wi-Fi | Private Tailscale route initially; optional direct LAN HTTPS later | Phone and awake PC reachable; isolated guest networks may prevent direct LAN |
| Mobile data / remote Wi-Fi | Tailscale private network, with private HTTPS serving | Tailscale on PC and phone; authenticated devices and network policy |
| No internet | Optional direct secured LAN mode after separate validation | Same reachable LAN and trusted HTTPS setup |

Start with Tailscale as the proposed external dependency for both same-network and off-network testing. It avoids designing a public relay, handling dynamic public IPs or requiring router port forwarding. Configure the agent to bind to loopback by default and use a private HTTPS proxy (e.g. Tailscale Serve); validate the setup against current official documentation before coding. Do not use public Funnel, public tunnels or unrestricted `0.0.0.0` bindings. Direct LAN mode must use authenticated HTTPS and explicit opt-in; do not silently fall back to plaintext or open firewall rules globally. Do not auto-install a VPN, bypass sign-in or accept third-party licenses for the user.

## 5. Phone dashboard

Mobile-first layout, large touch targets, dark theme aligned with the desktop tool. No credentials or private-server invitation URLs displayed.

| Section | Planned functions | Phase |
|---|---|---|
| Connection | Device name, agent state, dashboard state, last update | MVP |
| Activation | Open dashboard when closed; prevent duplicate processes | MVP |
| Macros | List saved macros, select one, start/run once, pause, resume, stop, status | V45 after IPC validation |
| Games | Running-instance count, saved game/account selection, launch selected | Later V45 milestone |
| System | CPU/RAM usage, session readiness, connection state | Later V45 milestone |
| Preview | On-demand desktop screenshot; no continuous video by default | V46 candidate |
| Device management | Switch between authorized PC and laptop | V46 candidate |
| Shutdown | Schedule/cancel or shut down with explicit confirmation | V46 candidate, disabled by default |
| Notifications | Optional status alerts and reconnect information | V46 candidate |

A remote command must produce an acknowledgment and final result. Distinguish **requested**, **accepted**, **running**, **failed**, **stale/offline** and **completed**; never infer success from an HTTP request alone. A dropped phone connection must not stop an already-running macro or replay a command automatically.

## 6. Command interface (proposal)

Versioned, authenticated endpoints. Names are provisional. Use POST for state-changing actions and GET only for read-only operations.

| Method and path | Purpose |
|---|---|
| `GET /api/v1/status` | Agent, application, version and session status |
| `POST /api/v1/app/open` | Launch known local executable if not already running |
| `GET /api/v1/macros` | Return safe macro identifiers and names |
| `POST /api/v1/macro/start` | Start selected saved macro or run once |
| `POST /api/v1/macro/pause` | Pause active macro |
| `POST /api/v1/macro/resume` | Resume paused macro |
| `POST /api/v1/macro/stop` | Stop macro and release held inputs using existing logic |
| `GET /api/v1/commands/{id}` | Return acknowledged command result |
| `GET /api/v1/system` | Read-only system metrics (later) |

Each state-changing command uses a unique request ID to prevent duplicate execution on retry, with a bounded recent-ID cache. Validate known macro IDs against the dashboard's live library; serialize commands and reject incompatible state transitions. Remote activation does not automatically start a macro. Preserve local F6/F8 behavior and make local stop take priority. Use only fixed commands with validated typed arguments; never accept arbitrary executable paths, shell commands, keystrokes, file reads or uploaded code.

## 7. Security, privacy and user control

| Risk | Required mitigation |
|---|---|
| Unauthorized control | Remote off by default; local opt-in and short-lived one-time pairing code or QR; trusted network plus app authorization |
| Stolen phone/session | Revoke paired devices locally; expire and rotate sessions; logout and disable remote access immediately |
| Browser cross-site attacks | Secure, HttpOnly, SameSite session cookies; CSRF token and Origin/Host validation; HTTPS; no broad CORS |
| Pairing brute force | Rate limits, short expiry, one-time use, high-entropy tokens and explicit local approval |
| Arbitrary command execution | Allowlisted protocol and fixed executable location; current-user IPC; no shell endpoint or elevation requests |
| Personal data exposure | No account credentials, invitation URLs, recorded keystrokes, tokens or screenshot contents in logs/API |
| Desktop screenshot privacy | Separate opt-in; authenticated on-demand capture only; no server retention by default; no capture while locked; `no-store` responses |
| Replay/double execution | Request IDs, bounded deduplication and serialized state transitions |
| Background exposure | Clear tray/dashboard status, local disable/revoke controls; no system service or privileged always-on listener |

Store pairing secrets securely under the current Windows user (e.g. DPAPI-protected storage); retain only necessary authorization metadata and audit events. Log event time, device identifier, command and outcome, never raw tokens or sensitive payloads. Limit log size and retention. Make autostart an opt-in per-user sign-in task or startup entry; remove it on uninstall or remote disable. Do not bypass UAC, SmartScreen, Windows lock screen, Microsoft license prompts or normal account authentication.

Existing macro behavior is unchanged by these security requirements: authorization checks apply to remote control, not ordinary local macro timing or desktop focus.

## 8. Performance and lifecycle requirements

- Standalone Go agent; no Electron, Chromium or background PowerShell polling process for HTTP serving.
- When remote is disabled, no agent/listener or remote polling should remain active.
- Default status refresh every five seconds only while the dashboard is visible; back off when idle/offline. Avoid screenshots and metrics sampling when no client requests them.
- On-demand previews only; bounded resolution and rate, no permanent screenshot files. Preview capture must not alter existing macro reference images.
- Bound HTTP request bodies, client sessions, command queue, caches and log sizes. Time out stalled requests.
- Existing macros continue if the agent or phone disconnects; agent restart never restarts a macro automatically. Report state as unknown until a fresh engine handshake.
- Measure agent-only idle RAM/CPU, dashboard open/closed, active phone session and macro running on real Windows hardware. Proposed initial target: under 30 MiB incremental idle working set and under 1% average idle CPU on a test PC, excluding Tailscale and the existing dashboard. These are targets, not measured results; adjust using profiling.

| PC state | Expected availability |
|---|---|
| Awake, signed in, unlocked | Full supported controls |
| Display off, PC awake/unlocked | Expected to work; verify screenshot/display behavior on actual hardware |
| Locked | Agent may report status; block new desktop macro activation and screenshots until interactive session is available |
| Signed out | Per-user agent not available |
| Sleeping / hibernating / powered off | Unavailable in V45 |
| Dashboard closed, agent running | Authorized remote open supported |

## 9. Development sequence and release gates

Do not begin remote feature implementation before the V44 baseline is safely stored and verified.

### Gate A — Publish existing work first
- [ ] Preserve V42 commit history; inspect current main and diff V44 source archive.
- [ ] Commit V43 changes and V44 source/build files in reviewable steps (or clearly document a combined V44 baseline if needed).
- [ ] Keep legacy BAT and executable source/build compatibility clear; remove duplicated stale engine only after verifying migration.
- [ ] Update README, CHANGELOG, PROJECT_STATUS, gitignore and build instructions; add this plan to `docs/V45_REMOTE_CONTROL_PLAN.md`.
- [ ] Add build/test workflow for Windows; publish source first, attach verified unsigned preview binaries separately when release tooling permits. No personal data or third-party Handle executables.
- [ ] Verify remote commit hashes and build artifacts. Test install, portable launch, uninstall, account access, legacy macro migration, cleanup, pause/resume and updates on Windows. Keep V42 and existing libraries recoverable.

### Gate B — Remote activation MVP (V45.0)
- [ ] Create the small Go agent and responsive status page with a fake/test engine.
- [ ] Implement loopback binding, local opt-in, pairing, authenticated sessions, revoke/disable and audit logging.
- [ ] Add optional per-user autostart and safe uninstall; implement known-path dashboard activation and single-instance behavior.
- [ ] Validate private HTTPS access from phone on Wi-Fi and mobile data; reject unauthorized requests.
- [ ] Verify dashboard closed/open, disconnect/reconnect and agent disabled behavior; profile idle resources.

### Gate C — Macro controls (V45.1)
- [ ] Implement versioned authenticated IPC and safe UI-thread dispatch.
- [ ] Add macro list, select, run once/start, pause, resume, stop and actual state feedback.
- [ ] Test remote stop during a hold, local F8 priority, command deduplication, simultaneous local/remote actions and stale UI.
- [ ] Preserve V43 macro schema and playback behavior.

### Gate D — Launcher and monitoring (V45.2)
- [ ] Add process count, saved games/accounts (safe labels only), controlled launch and required disconnect confirmation.
- [ ] Add CPU/RAM statistics and session state. Keep existing account authentication and Handle/UAC flow local when necessary.
- [ ] Package optional agent inside installer; verify upgrade, downgrade, disable and uninstall.
- [ ] Tag as preview until Windows acceptance tests pass.

### Later releases
V46: opt-in desktop previews, notifications, multiple-device dashboard and optionally confirmed shutdown. V47: evaluate Wake-on-LAN hardware/router prerequisites separately. These features must not delay the activation MVP.

## 10. Acceptance tests

| ID | Scenario | Expected outcome |
|---|---|---|
| A01 | V44 install/portable startup on Windows 10/11 | Dashboard opens; no routine visible PowerShell console; old data preserved |
| A02 | Remote disabled | No remote listener or agent autostart; local features unchanged |
| A03 | First pairing and revocation | Local approval required; invalid/expired/revoked sessions rejected |
| A04 | Same Wi-Fi and mobile data | Authorized phone sees status via private HTTPS; no public endpoint |
| A05 | Dashboard closed and phone sends Open twice | Exactly one dashboard opens; both requests receive meaningful status |
| A06 | Locked/sleeping/offline PC | UI reports unavailable or stale; no misleading success or queued macro start |
| A07 | Macro start, pause, resume, stop | Engine reports real state; stop releases held keys/buttons |
| A08 | Duplicate request / connection drop | No duplicate launch or replay; active macro continues |
| A09 | Local F8 while phone connected | Existing local emergency stop works and remote status updates |
| A10 | Invalid ID, malformed body, CSRF, invalid Origin | Request rejected without executing a command |
| A11 | Upgrade/rollback, uninstall | Macro data and legacy snapshots preserved; agent and its autostart removed on uninstall |
| A12 | Long idle run and active macro | Measure CPU, RAM and logs; no unbounded cache or request growth |
| A13 | Tailscale absent / network unavailable | Local tool still works; clear remote setup error |
| A14 | Two Windows sessions or two tool versions | Agent controls only paired user/session and compatible engine; no duplicate macro runner |

## 11. Open decisions before implementation

1. Choose the exact Tailscale onboarding instructions and private HTTPS configuration after verifying the current official docs; no external dependency has been installed by this plan.
2. Choose current-user IPC implementation and how single-instance detection is shared between V44 and V45 builds.
3. Decide whether direct LAN access without Tailscale is needed in V45 or later; it is not a blocker for the private-network MVP.
4. Set pairing expiry, session retention, log limits and tested performance budgets based on implementation and Windows profiling.
5. Confirm release artifact publishing workflow and Windows test machine availability. Current V44 binaries are unsigned and runtime untested.

## 12. Project status and handoff

This document records the agreed remote-control direction and proposed engineering safeguards. No V45 code, network listener, pairing service or remote access has been created by documenting it. Gate A includes publishing the V43/V44 source baseline and this plan, then validating Windows behavior before starting V45.0. See PROJECT_STATUS.md for the current verification status.

Source basis: the project discussion, uploaded V44 source archive, V44 README and live repository head as verified on December 15, 2026. Architecture, endpoints, performance targets, security mechanisms and release phases are proposed design decisions, not existing capabilities.
