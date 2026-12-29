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
