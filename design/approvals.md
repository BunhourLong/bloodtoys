# UI approvals

No UI code is written for a screen until it has a row here with **approved**.

- Only the user can approve, in the chat, after opening the HTML. Copy their words exactly. An agent, a reviewer, a loop or silence never counts as approval.
- Approval is per screen. "Yes, but change X" means: change X, show it again, wait.
- A later change to how an approved screen looks or behaves needs a new prototype and a new row.

| Screen | HTML to open | Tasks it unlocks | Status | Date | The user's words |
| --- | --- | --- | --- | --- | --- |
| Launcher panel (direction B, Fluent) | [b-fluent.html](prototypes/b-fluent.html) | 02, 13 | approved | 2026-12-28 | "I Like B more" |
| Suite shell — Home / switchboard (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — Tool page (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — Search results (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — Hotkey recorder and conflict (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — First run (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — Tray flyout (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Suite shell — About (F, combined) | [suite-f.html](prototypes/suite-f.html) | 17, 23, 27, 32, 35, 48, 58 | approved | 2026-12-29 | "yes that looks great going with f" |
| Shared overlay — Toast | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Shared overlay — On-screen label | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Shared overlay — Pill toolbar | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Shared overlay — Selection rectangle | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Shared overlay — Countdown | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Shared overlay — Border | [suite-overlays.html](prototypes/suite-overlays.html) | 27, 34, 37–45, 49–54 | approved | 2026-12-29 | "suite overlays already looks good tho" |
| Launcher — `:` prefix, tool rows and hotkey recorder | [suite-f.html](prototypes/suite-f.html) | 13, 17, 23 | approved | 2026-12-29 | "yes that looks great going with f" |
| Window tools — Zone editor A · Canvas | [windows-zones-a.html](prototypes/windows-zones-a.html) | 34, 35, 36 | waiting | 2026-12-29 | — |
| Window tools — Zone editor B · Precision | [windows-zones-b.html](prototypes/windows-zones-b.html) | 34, 35, 36 | waiting | 2026-12-29 | — |
| Window tools — Drag overlay | [windows-drag-overlay.html](prototypes/windows-drag-overlay.html) | 34, 37 | waiting | 2026-12-29 | — |
| Window tools — Workspaces | [windows-window-tools.html?screen=workspaces](prototypes/windows-window-tools.html?screen=workspaces) | 41 | waiting | 2026-12-29 | — |
| Window tools — Window switcher strip | [windows-window-tools.html?screen=switcher](prototypes/windows-window-tools.html?screen=switcher) | 09, 39 | waiting | 2026-12-29 | — |
| Window tools — Always on top, opacity and dimmer | [windows-window-tools.html?screen=focus](prototypes/windows-window-tools.html?screen=focus) | 38 | waiting | 2026-12-29 | — |
| Window tools — Mouse highlight, spotlight and crosshair | [windows-mouse-tools.html?screen=mouse](prototypes/windows-mouse-tools.html?screen=mouse) | 42 | waiting | 2026-12-29 | — |
| Window tools — Mouse jump | [windows-mouse-tools.html?screen=jump](prototypes/windows-mouse-tools.html?screen=jump) | 43 | waiting | 2026-12-29 | — |
| Window tools — Hot corners | [windows-mouse-tools.html?screen=corners](prototypes/windows-mouse-tools.html?screen=corners) | 43 | waiting | 2026-12-29 | — |
| Window tools — Accent picker | [windows-accent-guide.html?screen=accent](prototypes/windows-accent-guide.html?screen=accent) | 44 | waiting | 2026-12-29 | — |
| Window tools — Shortcut guide sheet | [windows-accent-guide.html?screen=guide](prototypes/windows-accent-guide.html?screen=guide) | 45 | waiting | 2026-12-29 | — |
| Window tools — On-screen keys | [windows-accent-guide.html?screen=osk](prototypes/windows-accent-guide.html?screen=osk) | 45 | waiting | 2026-12-29 | — |
| Keys — Remap list | [windows-keys-remap.html?screen=remaps](prototypes/windows-keys-remap.html?screen=remaps) | 16 | waiting | 2026-12-29 | — |
| Keys — Add rule | [windows-keys-remap.html?screen=add](prototypes/windows-keys-remap.html?screen=add) | 16 | waiting | 2026-12-29 | — |
| Keys — Edit rule | [windows-keys-remap.html?screen=edit](prototypes/windows-keys-remap.html?screen=edit) | 16 | waiting | 2026-12-29 | — |
| Keys — Key recorder | [windows-keys-remap.html?screen=recorder](prototypes/windows-keys-remap.html?screen=recorder) | 16 | waiting | 2026-12-29 | — |
| Keys — Hotkey conflict | [windows-keys-remap.html?screen=recorder&state=conflict](prototypes/windows-keys-remap.html?screen=recorder&state=conflict) | 16 | waiting | 2026-12-29 | — |
| Keys — Tap or hold | [windows-keys-beyond.html?screen=taphold](prototypes/windows-keys-beyond.html?screen=taphold) | 46 | waiting | 2026-12-29 | — |
| Keys — Layers and on-screen mark | [windows-keys-beyond.html?screen=layers](prototypes/windows-keys-beyond.html?screen=layers) | 46 | waiting | 2026-12-29 | — |
| Keys — Macro recorder and editor | [windows-keys-beyond.html?screen=macro](prototypes/windows-keys-beyond.html?screen=macro) | 46 | waiting | 2026-12-29 | — |
| Keys — Mouse buttons | [windows-keys-beyond.html?screen=mouse](prototypes/windows-keys-beyond.html?screen=mouse) | 46 | waiting | 2026-12-29 | — |
| Keys — Snippet library | [windows-snippets.html?screen=library](prototypes/windows-snippets.html?screen=library) | 47 | waiting | 2026-12-29 | — |
| Keys — Snippet editor | [windows-snippets.html?screen=editor](prototypes/windows-snippets.html?screen=editor) | 47 | waiting | 2026-12-29 | — |
| Keys — {input:Name} form | [windows-snippets.html?screen=form](prototypes/windows-snippets.html?screen=form) | 47 | waiting | 2026-12-29 | — |
| Screen tools — Capture flow A · Overlay strip | [screen-capture-a.html](prototypes/screen-capture-a.html?screen=capture) | 53 | waiting | 2026-12-29 | — |
| Screen tools — Capture flow B · Workbench | [screen-capture-b.html](prototypes/screen-capture-b.html?screen=capture) | 53 | waiting | 2026-12-29 | — |
| Clipboard — A · Workbench | [clipboard-panel-a.html](prototypes/clipboard-panel-a.html?screen=clipboard) | 55 | waiting | 2026-12-29 | — |
| Clipboard — B · Quick list | [clipboard-panel-b.html](prototypes/clipboard-panel-b.html?screen=clipboard) | 55 | waiting | 2026-12-29 | — |
| Screen tools — Colour picker · Loupe | [screen-color.html?screen=loupe](prototypes/screen-color.html?screen=loupe) | 49 | waiting | 2026-12-29 | — |
| Screen tools — Colour picker · Editor | [screen-color.html?screen=editor](prototypes/screen-color.html?screen=editor) | 49 | waiting | 2026-12-29 | — |
| Screen tools — Colour picker · Contrast check | [screen-color.html?screen=contrast](prototypes/screen-color.html?screen=contrast) | 49 | waiting | 2026-12-29 | — |
| Screen tools — Screen ruler | [screen-ruler.html?screen=ruler](prototypes/screen-ruler.html?screen=ruler) | 50 | waiting | 2026-12-29 | — |
| Screen tools — Text & QR extractor | [screen-extract.html?screen=extract](prototypes/screen-extract.html?screen=extract) | 51 | waiting | 2026-12-29 | — |
| Screen tools — Zoom & draw toolbar | [screen-zoom.html?screen=zoomdraw](prototypes/screen-zoom.html?screen=zoomdraw) | 52 | waiting | 2026-12-29 | — |
| Screen tools — Break timer | [screen-zoom.html?screen=break](prototypes/screen-zoom.html?screen=break) | 52 | waiting | 2026-12-29 | — |
| Screen tools — Screen recorder · Controls | [screen-recorder.html?screen=recorder](prototypes/screen-recorder.html?screen=recorder) | 54 | waiting | 2026-12-29 | — |
| Screen tools — Screen recorder · Live overlay | [screen-recorder.html?screen=live](prototypes/screen-recorder.html?screen=live) | 54 | waiting | 2026-12-29 | — |
| Clipboard — Paste as menu with preview | [screen-paste.html?screen=pasteas](prototypes/screen-paste.html?screen=pasteas) | 56 | waiting | 2026-12-29 | — |
| Clipboard — AI paste | [screen-paste.html?screen=ai](prototypes/screen-paste.html?screen=ai) | 57 | waiting | 2026-12-29 | — |
| Files — Bulk rename A · Workbench | [files-rename-a.html?screen=rename](prototypes/files-rename-a.html?screen=rename) | 61 | waiting | 2026-12-29 | — |
| Files — Bulk rename B · Review sheet | [files-rename-b.html?screen=rename](prototypes/files-rename-b.html?screen=rename) | 61 | waiting | 2026-12-29 | — |
| System — System editors A · Workbench (Hosts, Environment, Registry) | [system-editors-a.html?screen=editors](prototypes/system-editors-a.html?screen=editors) | 66, 67, 68 | waiting | 2026-12-29 | — |
| System — System editors B · Live diff (Hosts, Environment, Registry) | [system-editors-b.html?screen=editors](prototypes/system-editors-b.html?screen=editors) | 66, 67, 68 | waiting | 2026-12-29 | — |
| Files — Peek · Preview window | [files-peek.html?screen=peek](prototypes/files-peek.html?screen=peek) | 59, 60 | waiting | 2026-12-29 | — |
| Files — Image resize & convert | [files-image.html?screen=image](prototypes/files-image.html?screen=image) | 62 | waiting | 2026-12-29 | — |
| Files — Who is using this file | [files-locksmith.html?screen=locksmith](prototypes/files-locksmith.html?screen=locksmith) | 63 | waiting | 2026-12-29 | — |
| Files — New from template | [files-new.html?screen=new](prototypes/files-new.html?screen=new) | 64 | waiting | 2026-12-29 | — |
| Files — Folder size map | [files-disk.html?screen=sizes](prototypes/files-disk.html?screen=sizes) | 65 | waiting | 2026-12-29 | — |
| Files — Duplicate files | [files-disk.html?screen=dupes](prototypes/files-disk.html?screen=dupes) | 65 | waiting | 2026-12-29 | — |
| System — Display & audio flyout · Display | [system-display-audio.html?screen=display](prototypes/system-display-audio.html?screen=display) | 70, 71 | waiting | 2026-12-29 | — |
| System — Display & audio flyout · Audio | [system-display-audio.html?screen=audio](prototypes/system-display-audio.html?screen=audio) | 70, 71 | waiting | 2026-12-29 | — |
| System — Keep awake | [system-awake-theme.html?screen=awake](prototypes/system-awake-theme.html?screen=awake) | 69 | waiting | 2026-12-29 | — |
| System — Theme schedule | [system-awake-theme.html?screen=theme](prototypes/system-awake-theme.html?screen=theme) | 69 | waiting | 2026-12-29 | — |
| Sharing — Shared PCs · Pairing | [system-shared.html?screen=pairing](prototypes/system-shared.html?screen=pairing) | 73 | waiting | 2026-12-29 | — |
| Sharing — Shared PCs · Layout of screens | [system-shared.html?screen=layout](prototypes/system-shared.html?screen=layout) | 73, 74 | waiting | 2026-12-29 | — |
| Sharing — Shared PCs · Connection states | [system-shared.html?screen=connection](prototypes/system-shared.html?screen=connection) | 73, 74 | waiting | 2026-12-29 | — |
| Launch — Launcher rows · Service, process, registry key, terminal and WinGet | [files-launcher.html?screen=rows](prototypes/files-launcher.html?screen=rows) | 76 | waiting | 2026-12-29 | — |
| Launch — Launcher rows · perf rows | [files-launcher.html?screen=perf](prototypes/files-launcher.html?screen=perf) | 76, 77 | waiting | 2026-12-29 | — |
| Shell — Performance dock on each edge | [files-dock.html?screen=dock](prototypes/files-dock.html?screen=dock) | 77 | waiting | 2026-12-29 | — |
| Shell — Extensions · List | [files-extensions.html?screen=extensions](prototypes/files-extensions.html?screen=extensions) | 78 | waiting | 2026-12-29 | — |
| Shell — Extensions · Permission question | [files-extensions.html?screen=permission](prototypes/files-extensions.html?screen=permission) | 78 | waiting | 2026-12-29 | — |
| Shell — Extensions · Extension stopped | [files-extensions.html?screen=stopped](prototypes/files-extensions.html?screen=stopped) | 78 | waiting | 2026-12-29 | — |
| Shell — Move from PowerToys · Import | [files-backup.html?screen=import](prototypes/files-backup.html?screen=import) | 79 | waiting | 2026-12-29 | — |
| Shell — Move from PowerToys · Backup | [files-backup.html?screen=backup](prototypes/files-backup.html?screen=backup) | 79 | waiting | 2026-12-29 | — |
| Shell — Move from PowerToys · Restore | [files-backup.html?screen=restore](prototypes/files-backup.html?screen=restore) | 79 | waiting | 2026-12-29 | — |
