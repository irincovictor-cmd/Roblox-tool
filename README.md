# Roblox Tool V42 Preview

**Install:** run `RobloxTool-V42-Setup.exe`, then open **Roblox Tool** from the desktop or Start menu. No administrator rights needed to install. The installer is unsigned, so Windows SmartScreen may warn you (More info, then Run anyway, only if you got the file from a source you trust).

**Portable:** extract the ZIP and run `Roblox Tool.bat`. Windows 10/11. Close older versions first. Use only where automation is permitted.

**Uninstall:** Windows Settings, Apps. Your accounts and macros stay in `%LOCALAPPDATA%\RobloxDualLauncher`.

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

Settings are copied from macros-v36.json into macros-v37.json on first launch; prior files are retained. Windows runtime, PowerShell parsing, and C# compilation could not be tested in this Linux environment. For V42, the PowerShell parsed and the C# compiled under PowerShell 7 and Mono on Linux; nothing has been run on Windows. Treat it as a preview.
