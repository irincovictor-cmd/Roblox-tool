# Roblox Tool V44.1 Preview — Git-free updater

**Windows 10/11 x64.** Close older versions first. Use automation only where permitted.

- **Install:** double-click `RobloxTool-V44.1-Preview-Setup.exe`, then choose OK. Installs per user in `%LOCALAPPDATA%\Programs\Roblox Tool`, creates Desktop and Start menu shortcuts named `Roblox Tool V44`, registers an uninstall entry and opens the dashboard. No administrator rights required for the installation itself.
- **Portable:** double-click `RobloxTool-V44.1-Preview-Portable.exe`. The executable embeds the V43-based engine and writes it to a versioned `%LOCALAPPDATA%\RobloxToolRuntime` cache. No external BAT or runtime download is required to open the dashboard. Windows PowerShell 5.1 and its Windows Forms / .NET components are required and are normally included in Windows 10/11.
- **Launcher dependencies:** Microsoft Edge and Roblox Player must already be installed for game launching. Microsoft Handle is downloaded on demand from Microsoft, signature checked, and requires one-time license acceptance. Existing accepted dependencies are reused. Windows UAC approval for elevated operations is not bypassed. Account sign-in and any manual browser confirmation remain necessary when required.
- **Prompts:** the normal dashboard starts without a console. Opening Manage Accounts no longer asks to close running games. Play selected asks once in a Windows dialog if a new batch would disconnect games; the account manager still uses its interactive console. Setup, uninstall, destructive actions, errors and Windows security prompts are retained. No machine-wide PowerShell policy or security setting is changed.
- **Update:** install V44.1 once manually to bootstrap the new updater. With a configured publisher public key, it checks signed public GitHub releases from this repository at startup, shows a Yes/No/Cancel update prompt, and offers manual checking, startup opt-out and restore in Updates. No Git or GitHub account is required for public release downloads. The unconfigured preview has online updates disabled until a publisher public key is embedded. Get trusted builds from [GitHub Releases](https://github.com/irincovictor-cmd/Roblox-tool/releases) once published. See [V44.1 release instructions](docs/V44_1_UPDATE_SYSTEM.md).
- **Uninstall:** Windows Settings > Apps > Roblox Tool V44.1 Preview. The uninstall removes the installed program and its own shortcuts, not `%LOCALAPPDATA%\RobloxDualLauncher` or the shared executable runtime cache. Older shortcuts and versions are not removed automatically.
- **Security notice:** the executables are unsigned. SmartScreen or organizational policy may warn or block them. Do not disable Windows security controls. Verify SHA-256 hashes against the supplied manifest and use only trusted copies; hashes are not a digital signature.

## AI handoff and project documentation

If another AI assistant or developer is taking over, start with [AI_HANDOFF.md](AI_HANDOFF.md). It explains the source-of-truth files, architecture, current implementation, data locations, compatibility requirements and development environment. Then review the [project history](docs/PROJECT_HISTORY.md), [known issues](docs/KNOWN_ISSUES.md), the [roadmap](docs/ROADMAP.md), the [development workflow](docs/DEVELOPMENT_WORKFLOW.md), and the [RoALT reference research](docs/ROALT_REFERENCE_RESEARCH.md). The updater, Account & Instance Manager and V45 remote-control plans remain separately documented.

## Build from the GitHub source

Install Go 1.23 or a compatible newer Go toolchain on Windows. In the repository root, run the following in PowerShell:

```powershell
.\Build.ps1
```

The script builds the portable launcher first (the installer embeds it), runs Go vet, and writes both EXEs to `dist/`. If local execution policy prevents running the build script, follow your administrator's approved script-running procedure; no system-wide policy change is needed. Run `powershell -NoProfile -File tests/Check-Engine.ps1` to parse the embedded PowerShell sections without launching the tool. The Windows CI workflow runs the parser, builds both executables and publishes CI artifacts (unsigned previews). The original uploaded preview hashes are recorded in `SHA256SUMS.txt`; hashes from a different compiler may differ.

The root `Roblox Tool.bat` remains the **V43 legacy fallback** for existing Git-clone users. It is not the V44.1 executable engine. `launcher/engine.bat` is the authoritative V44.1 engine; later changes should be made there. The executable installer/portable build does not use the Git updater. See [project status](PROJECT_STATUS.md), [Windows smoke tests](docs/WINDOWS_SMOKE_TEST.md), and [V45 remote plan](docs/V45_REMOTE_CONTROL_PLAN.md). Remote control is planned, not implemented.

## Record
Pick a macro, click **Record**, do the steps, then press F8. The recording is added to the end of the list as one action that keeps how long each press lasted, the pauses between them, and keys held together. The pause before your first input is not kept. A recording with a single input becomes a normal action.

**Edit** renames it, sets repeat and the wait after it, or splits it into separate actions. Edit Layout does not move clicks inside a recording; split it first. F6 and F8 are not recorded, and drags and mouse paths are not captured. Keys are saved as plain text, so never type passwords while recording.

## Reordering
Drag an action to move it; the other rows slide apart to show where it lands. Ctrl+click or Shift+click selects several (Ctrl+A for all), then drag, Copy or Remove them together. Ctrl+Up/Down moves the selection one place.

## Action list shortcuts
Enter edits, Del removes, Ctrl+D duplicates, Ctrl+Z undoes the last list change.

## Image Detect
Open an existing or new Image Detect action. Its optional **If image matches** list is directly in the editor. With no children it performs the normal click; with children it runs those actions in order instead. Remove all children to restore the normal click. One level of conditional grouping is supported.

## Edit Layout
Open the desired macro, arrange the target applications on your desktop, then choose **Edit Layout**. The editor captures a static desktop preview (not a live feed). Drag red click circles and green image rectangles. Select a region to see its captured reference thumbnail in the movable toolbar, then drag its edges/corners to resize it. Dragging/resizing an image region also adjusts its associated default click proportionally; drag the red circle separately afterward if desired. The toolbar selector helps select overlapping items. The eye button temporarily hides all circles, regions and handles without changing their coordinates; click it again to restore them. Save layout commits all edits; Cancel discards them. Normal clicks capture small visual thumbnails on positioning; old points can receive thumbnails by saving Edit Layout. Original reference images are retained when resizing. Match accuracy still depends on target appearance.

## Export/import
Macro exports are ZIP files containing macro.json with embedded PNG images and click thumbnails. V37 includes the virtual desktop bounds. Imports scale positions and image region sizes proportionally when that metadata exists. V36 exports without screen metadata retain original coordinates. Verify imported layouts before execution. Accounts and private-server links are not included; check captured thumbnails for sensitive screen content before sharing.

## Running
Start or Run once hides the dashboard and displays a floating Pause/Stop control at the current dashboard top-left (adjusted only to keep it on screen). Resume uses the dashboard’s latest position. Pause returns to the dashboard and enables Resume. F6 starts/pauses/resumes; F8 stops. A paused hold is released and counted as completed; an unsent click resumes from the pending point and rechecks its image if applicable. Move the floating bar away from targets; covered points/regions are skipped.

On first launch, V43 copies the latest existing library (starting with macros-v37.json) to macros-v43.json and saves schema version 2. V42 and older files stay unchanged. Rolling back opens the older library; V43 changes remain in its separate file. New captures are stored in snips-v43. Normal shutdown removes only unreferenced V43-generated PNGs at least 24 hours old, after successful save and verification of current and backup macro files. Older screenshots are not deleted. Thumbnails load only for visible rows, with a 128-entry LRU cache. Windows runtime, PowerShell parsing, and C# compilation could not be tested in this Linux environment. V42 previously passed Linux parsing/compilation checks. V43 changes have not been compiled or run on Windows. Treat it as a preview.


## V44 verification
Windows x64 executable cross-compilation and Go vet completed on Linux. Setup, shortcuts, uninstall, PowerShell/WinForms runtime, macro execution and actual game launching have not been tested on Windows. V44 keeps the V43 macro format and cleanup behavior; no macro timing, cursor motion, or image matching change.

## V44.1 verification
The updater uses signed manifests and a separate file-replacement helper. Existing macro actions, timing, matching and storage are unchanged. The startup prompt checks before the dashboard opens (five-second network timeout); manual checking closes and reopens the dashboard only after a successful macro save. The Windows update and rollback paths require live testing. See the release instructions for provisioning and test steps.
