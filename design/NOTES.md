# Launcher UI directions — design review

HTML prototypes for the BloodToys launcher panel, produced before any launcher UI code (user rule: approved HTML prototype first; see `plan/spec.md` A12). Nothing under `src/` changes for this.

## View and try

- Open `design/prototypes/launcher-directions.html` in any browser — it is one self-contained file (fonts and icons inlined, no server, no network). Click any of the three panels and type.
- Standalone files for a single direction: `design/prototypes/a-lumen.html`, `b-fluent.html`, `c-ledger.html`.
- Screenshots: `design/screens/<direction>-fire.png`, `<direction>-empty.png`, plus `review-board.png`.

Shared interactions in all three (same sample data, same 680 × 420 frame):

- Click a panel, type to filter; `↑` / `↓` move (wraps), hover selects, `Enter` shows an action toast, `Esc` hides, clicking the desktop hides, reopening clears the query and focuses the input.
- State chips jump to: empty query (8 recent apps + prefix hint row), `fire` (7 results from the 12-item sample pool), `= 42 * 1337` (calculator row), `> ipconfig` (shell command row). Also implemented: `??` web, `<` windows, `$` system.
- Sample pool covers 6 apps, 1 system command, 1 calculator expression, 1 web search, 1 file, 1 window, 1 shell command. Icon glyph tiles stand in for extracted app icons (the production fallback).
- Embedded preview fonts are open proxies for the Windows fonts the real app uses through DirectWrite: Selawik ↔ Segoe UI Variable, Newsreader ↔ Sitka Display, Cascadia Mono ↔ Cascadia Mono / Consolas.

## The three directions

### A · Lumen — dark glass, Spotlight lineage

- **Optimises for:** atmosphere and craft. Warm ember accent, large 24px query, 54px rows, soft luminous selection pill with a 3px notch, generous 22px radius.
- **Tradeoff:** fewer rows visible (about 5 at once), the most "designed" surface; glass cues are faked with a 2-stop gradient and rim border, not real blur.
- **Risky in Blood:** low. Fills, 2-stop gradient, 1px border, one shadow, radius, text, icons. The pulse mark is a small canvas or bitmap. Selection fade 90–140ms.
- **Tokens:** surface `#22242B → #16171C → #101116`; text `#F8F7F4` / `#8F919B`; accent `#FF6A3D`; radius 22px; rows 54px.

### B · Fluent — Windows 11, Mica-like layers

- **Optimises for:** native familiarity and density. Opaque layered dark surfaces, Segoe UI Variable at 16/14/12, 44px rows, 8px radius, Windows accent blue, a 3px accent selection pill with a subtle fill, Fluent keycaps, an "All" filter chip.
- **Tradeoff:** least surprising; the look depends on good Segoe metrics, and Mica translucency is approximated by flat layers so it reads as "WinUI Command Palette", not glass.
- **Risky in Blood:** low. Same primitive set as A, smaller radii and tighter spacing. Selection fade 90–120ms.
- **Tokens:** surface `#2A2A2A → #212121 → #1D1D1D`; text `#FFFFFF` / `#A6A6A6`; accent `#60CDFF`; radius 8px; rows 44px.

### C · Ledger — warm paper, editorial, light-first

- **Optimises for:** distinctiveness and typographic character. Serif 27px query (Sitka Display on Windows, Newsreader in the preview), warm paper, mono metadata and 01–07 index numerals, ink-inverted selection block with a vermilion edge, 42px rows, 12px radius, all 7 results visible at once.
- **Tradeoff:** light surface contrasts with a dark desktop and breaks the dark-first assumption; serif input text is unusual for a launcher and must be legible at speed. Highest personality, lowest familiarity.
- **Risky in Blood:** low-medium. All primitives exist (fills, gradient, border, shadow, text, icons); the serif is a system font on Windows (Sitka Display); mixed serif/sans/mono requires three font families kept warm.
- **Tokens:** surface `#FCF9F3 → #F5F0E5`; ink `#191510` / secondary `#7A7064`; accent `#D9482B`; radius 12px; rows 42px.

## Performance guardrails (all three)

- Show is instant: no show animation, no blur/backdrop filter, no bitmap decode on the show path. The desktop backdrop exists only in the mockup.
- Zero idle motion; no particles, gradients do not animate. Only a short selection/feedback transition (90–160ms) on user input, disabled for reduced motion.
- Heights are fixed per row; the list is clipped and scrolls (virtualize for 8+ rows per spec R7). Every visual maps to `pkg/ui` style primitives (bg/gradient, radius, border, shadow, font, image/canvas).

## Three things to try

1. Click into **A** and hold `↓` through the list — watch the selection wrap and the list keep the selected row in view; then type a few letters quickly.
2. Hit the `empty` chip on each, then `= 42 * 1337` and `> ipconfig` — compare how each direction handles a single calculator row and the prefix hint row.
3. Press `Esc` (or click the desktop margin) on each and reopen from the hidden state — the query clears and the input takes focus again.

## Status

Waiting on the user's pick (A, B, C, or a named mix). Once chosen, record the decision in `design/direction-approved.md` and the concrete tokens in `plan/spec.md` → `## Chosen design`; task 02 then implements the spike panel with those tokens.

---

# Suite shell & shared overlays — task 22 (approved 2026-12-29: F and the overlays)

The suite shell design is the gate for Settings, tray, first run, About and every overlay tool (spec A12/A12a). Nothing under `src/` changed for it.

## Open this first

- **`design/review-suite.html`** — the one review page: links every prototype, shows every screen/state screenshot, lists the decision and the six open A/B questions.
- Interactive prototypes: `design/prototypes/suite-a.html`, `suite-b.html`, `suite-overlays.html`. Each is one self-contained HTML file (fonts are embedded data URIs; no network).
- Screenshots: 51 files in `design/screens/suite-*.png` — 16 per direction (32) + 6 overlay components × 3 themes (18) + the dark overlay board (1).
- Approvals: 13 new rows in `design/approvals.md`, all `waiting`.

## Two directions, same journey and sample data

Both directions carry the same 40 tools in the same eight groups (Windows, Mouse, Keyboard, Screen, Clipboard, Files, System, Sharing) plus Launch as Core, the same initial state (6 on; Zones off; Screen Recorder failed because the selected microphone is disconnected; Hosts Editor needs admin; PowerToys running; config backup example with 2 problems). Tokens are the approved Fluent ones: 8px frame, 4px controls, `#60CDFF` accent, 24px gradient glyph tiles, Segoe UI Variable (Selawik preview) and Cascadia Mono; light uses `#0067C0`; high contrast is black/white/`#FFFF00`.

### A · Switchboard (`suite-a.html`)

- **Optimises for:** glanceable state and confidence. Home is a grouped switchboard of cards with switches directly on them, one line of description and status badges; clicking a card pushes a full tool page. Search replaces the page with ranked Tools / Settings / Actions rows. Hotkey recorder is a modal dialog. First run is a centred welcome with pick cards; tray flyout is a mini switchboard.
- **Tradeoff:** with 40 tools Home is a long scroll and larger targets show fewer tools per screen; search and group headings carry navigation. The grid is three columns at 960 and 720 × 520 (narrower cards), two columns at 200% text on the 960 window, and one column at 720 × 520 with 200% text. The modal recorder covers the tool page while recording and traps focus until closed.

### B · Index (`suite-b.html`)

- **Optimises for:** search-first keyboard speed and density. The left rail is the grouped switchboard (dense rows, inline switches, sticky headings and counts); the right pane is Home on launch and becomes a tool inspector or search-result preview. Hotkey recorder expands inline under the hotkey row. First run splits into an intro and three numbered steps; tray flyout is a compact command list.
- **Tradeoff:** tighter hit targets and less description room; the switchboard is a long scroll after ~15 rows. Below 840 px or at 200% text the split collapses to one pane (list or inspector, with a Back button), so you never see both at once.

### Shared journey (both, keyboard-only)

Open Settings → <kbd>Ctrl</kbd>+<kbd>K</kbd> → type `zones` → <kbd>Enter</kbd> opens Zones with focus on its switch → <kbd>Space</kbd> turns it on → <kbd>Tab</kbd> once reaches <kbd>Change</kbd> for the Layout picker (`Win + Alt + Z`) → <kbd>Enter</kbd> opens the recorder → record `Win + Shift + \`` → conflict with **PowerToys · FancyZones** (PowerToys is running) and Save is disabled → <kbd>Enter</kbd> accepts the free suggestion `Win + Ctrl + Z` → <kbd>Enter</kbd> saves, the row updates and a toast confirms. `Alt + Space` in the recorder shows an internal conflict with Launch; both recorders also expose clickable/keyboard-focusable example chords.

### States shown in both

- PowerToys running → conflict banner on Home (Review overlaps expands the FancyZones / Keyboard Manager overlap list; Dismiss hides it).
- Failed tool → Screen Recorder card/row badge and tool page banner with the disconnected microphone reason, Retry and Open log.
- Needs admin → Hosts Editor (plus File Locksmith, Environment Editor, Registry Preview) explains BloodToys stays non-elevated and asks Windows once; `Continue with admin` button.
- Invalid config with backup → red banner lists 2 problems (`line 12 outer_gap`, `line 21 [tools.zonez]`), says the edited config.toml was left untouched and values come from config.toml.bak (14:32), with See problems / Open config folder / Keep backup.
- Empty search → `xyzzy` shows suggestions; A centres one empty panel, B keeps a short rail message plus search tips in the inspector.
- Themes/scale/size: Dark, Light, High contrast; 100% and 200% text; 960 × 660 and the 720 × 520 minimum window.

## Shared overlay look (`suite-overlays.html`)

One Fluent set for every overlay task: **toast, on-screen label, pill toolbar, selection rectangle, countdown, border**, each shown in dark and light (and high contrast via the Preview toggle; all three theme variants are also in `design/screens/suite-overlay-*-*.png`). Interactive: toolbar tool buttons switch active state, Replay toast re-triggers the 140ms fade, Replay countdown runs 3-2-1 with the ring, text scale 100%/200%, high-contrast preview.

Tokens: toast `#2D2D2D`/`#FFFFFF`/`#000` 6px radius max 340px, 12px/11px text, 2.2s info / 4s with action; label `#1D1D1D`/`#FFFFFF`/`#000` 4px radius, 11px with Cascadia Mono numbers; pill toolbar 44px tall, 34px round buttons, 999px radius, one accent Done; selection 2px accent border, 8px handles, mono size tag, dim outside; countdown 104px plate, 3px ring, 1s steps, Esc cancels; border 2px accent + 4px corner ticks. Rules: click-through except toolbar buttons, never steal focus, no blur/glow, no idle motion, reduced motion swaps instantly, hide in full-screen games (task 27).

## Keyboard-only verification and slow steps

A scripted Chrome 159 headless run (CDP `Input.dispatchKeyEvent` only, no mouse) walked the whole journey in both directions:

| Direction | Steps | Physical key presses | Total (incl. automation round-trips) | Result |
| --- | --- | --- | --- | --- |
| A · Switchboard | 10 | 16 | ≈ 270–285 ms | passed; 0 console errors |
| B · Index | 10 | 16 | ≈ 270–285 ms | passed; 0 console errors |

Exact keys: `Meta+K` (2 keys), `z o n e s`, `Enter`, `Space`, `Tab`, `Enter`, `Meta+Shift+Backquote` (3 keys), `Enter`, `Enter` — 10 steps, 16 physical key presses. Every step answered in under 40 ms across repeated runs (slowest observed: 34 ms A / 28 ms B; typing 5 letters took 21–30 ms).

Slow or awkward steps to know:

1. **Recording the conflict chord on macOS.** The browser maps Win to Cmd, and macOS may keep `Cmd+Shift+\` for itself, so the real chord may not reach the page. Both recorders put an example chip one Tab stop after the capture pad (`Win + Shift + \``), and Enter triggers the same conflict; that path adds two key presses. In the headless test the chord itself arrived and worked.
2. **First Tab after switching Zones on** lands directly on the first hotkey's Change button (1 Tab), in both directions; the second hotkey is one more button only if wanted.
3. **B at 720×520 or 200% text** replaces the list with the inspector; going back to the switchboard is a Back button (one extra step). This is the deliberate B tradeoff, not a bug. A at the same sizes needs scrolling to reach later groups.
4. The Stop at the end of the modal/inline recorder is a single Escape; focus returns to the Change button.

Follow-up review fixes verified by scripted checks: in A the modal recorder traps Tab/Shift+Tab inside the dialog so the background page cannot be reached or changed; in B opening another tool (or any screen/state change) clears the inline recorder, the review-bar chip unpresses, and Ctrl+K works again. Both re-checked with 0 console errors.

Also checked by scripted DOM/mouse-style clicks in both directions (all passed, 0 console errors): review-bar theme/scale/size switches, all state chips, search → setting row jump + option stepper, home switch toggle, recorder example → suggestion → save, option toggle/reset, first-run picks/import/start, tray switch/close/open/settings link, About, compact 720 navigation (B), Escape closes recorder. Overlay scripted check passed: 6 components, toolbar active tool, countdown 3→2→1→reset, toast Undo, high contrast view, 200% scale.

## Status

The user approved F on 2026-12-29 (`design/approvals.md`, `design/direction-approved.md`). `design/review-suite.html` is the older A/B review page; `suite-f.html` is the contract now.

## More directions: C, D and E (added 2026-12-29 at the user's request)

Open `design/choose-suite.html`: it shows all five directions in one page. Same 40 tools, journey, states and Fluent tokens as A and B.

- **C · Keymap** (`suite-c.html`): the settings page is a keyboard, one layer per modifier set. Free, taken and Windows-owned keys are visible while recording. Clicking an empty key gives it a tool. Cost: 25 of 40 tools have no hotkey and live in the list below.
- **D · One panel** (`suite-d.html`): no settings window; tools, options and the recorder are rows in the approved launcher. Cost: one list at a time, no overview.
- **E · Workbench** (`suite-e.html`): only tools that are on, as live panels; the rest sit in eight drawers; tool pages have a preview to try first. Cost: every tool needs its own panel and preview. Only 8 tools have a real preview here; the others show a placeholder.

Checked in headless Chrome from `file://`: the keyboard-only journey passes in all three (C 13, D 12, E 13 key presses), every button on 12 screens and states was clicked, 0 script errors, 0 network requests. Not checked: a screen reader, real Windows, Firefox and Safari.

- **F · Combined** (`suite-f.html`, approved 2026-12-29): E is the settings window, D's rows live in the launcher, C's keyboard is the hotkey recorder in both. Changes to the approved launcher: a `:` prefix and chip for tools, tool results next to apps, `Ctrl+J` / `Ctrl+K` to move, and the panel grows to 548px while recording a hotkey. Build order: launcher rows, recorder, workbench window, then live panels tool by tool. The keyboard-only journey passes in the window (13 key presses) and in the launcher; every button on 16 screens and states was clicked with 0 errors.

---

# Window, mouse and keyboard tools — task 32 (approved 2026-12-29: user said “Approval for all”)

The design gate for the window, mouse and keyboard tools (spec A12/A12a). Nothing under `src/` changed for it. Screens fit the approved **F, combined** shell (`suite-f.html`): tool pages use the 960×660 F window; preview/editor screens put preview left and controls right (1.18fr / 1fr for both zone editors, Add/Edit rule and Snippet editor; 1fr + 304–320px rail for the other preview screens), and list-centric screens (Workspaces, Remaps, Snippets library) use master-detail splits. Overlay scenes and the window switcher/focus scenes are shown in context on a 1040-wide desktop frame, and the shared overlay set from `suite-overlays.html` (toast, label, pill toolbar, selection, countdown, border) is reused with its exact tokens.

## Open this first

- **`design/review-windows.html`** — the one review page: links every prototype, shows every screen and state, explains the decision and lists open questions Q1–Q7 as A/B.
- Interactive prototypes (self-contained, embedded fonts, no network):
  - `design/prototypes/windows-zones-a.html` — Zone editor A · Canvas
  - `design/prototypes/windows-zones-b.html` — Zone editor B · Precision
  - `design/prototypes/windows-drag-overlay.html` — drag overlay states
  - `design/prototypes/windows-window-tools.html` — Workspaces, Window switcher, Always on top · opacity · dimmer
  - `design/prototypes/windows-mouse-tools.html` — Mouse helpers, Mouse jump, Hot corners
  - `design/prototypes/windows-accent-guide.html` — Quick Accent picker, Shortcut guide, On-screen keys
  - `design/prototypes/windows-keys-remap.html` — Remap list, Add rule, Edit rule, Key recorder/conflict
  - `design/prototypes/windows-keys-beyond.html` — Tap or hold, Layers, Macro, Mouse buttons
  - `design/prototypes/windows-snippets.html` — Snippet library, Snippet editor, `{input:Name}` form
- Screenshots: 141 PNGs in `design/screens/windows-*.png` — every screen × every state in dark (95 states total), plus light and 200% text per screen. Prototypes also include the high-contrast toggle in the top bar.
- Approvals: 24 new `waiting` rows in `design/approvals.md` (not approved; no Blood UI code written).

## Zone editor — two directions, same job

Both start with 2 zones on a 3440 × 1440 ultrawide and do the same 8 steps: add zone (3), select 2 + 3, merge (2), gap 24 px, key 1, undo, redo. Both have numeric width % and gap px entry, inline errors, empty state and key picker. Both use the F tool-page grid: preview left (1.18fr), controls right (1fr), one column at 200% text.

- **A · Canvas** (`windows-zones-a.html`): monitor-first; layout tabs sit above the monitor on the left, Inspector on the right; click zones or drag divider handles, key picker opens after **Assign key…**. Tradeoff: direct spatial feel, one extra click for the key; inspector scrolls at 660 px when picker opens (picker scrolls into view).
- **B · Precision** (`windows-zones-b.html`): preview on the left with clickable change history; controls on the right with zone rows width % + px, − / + gap stepper, visible keys 1–9. Tradeoff: no preview drag, longer form focus path, one fewer click for a key.

### Journey timing and counts (headless Chrome 159, CDP input, includes automation round-trips)

| Direction | Mode | 8-step journey | Input count | 3-run range | Result |
| --- | --- | --- | --- | --- | --- |
| A · Canvas | Mouse | add → select 2 → select 3 → merge → gap 24 → key 1 → undo → redo | 9 mouse actions + 3 typed keys (`2`,`4`,`Enter`) | 294–322 ms | 2 zones, gap 24, key 1; undo key null → redo key 1 |
| A · Canvas | Keyboard only | `a 2 3 m g 2 4 Enter k 1 z y` | 12 key presses, 0 mouse | 276–279 ms | same final state; 0 console errors |
| B · Precision | Mouse | same 8 steps | 8 mouse actions + 3 typed keys | 287–291 ms | same final state |
| B · Precision | Keyboard only | same 12 keys | 12 key presses, 0 mouse | 277–284 ms | same final state; 0 console errors |

Slow/awkward steps: triple-click selects the gap field for the mouse path; keyboard `G` focuses and selects it. A needs one extra click to open the key popover; B's key strip is one click. Timing includes CDP round-trips; every step answered well under 100 ms in this run.

## One-direction screens

- **Drag overlay** (`windows-drag-overlay.html`): idle zones, hovered zone with snap label, two zones joined at an edge (link bar + join label + pill), monitor with no layout (empty), layout-read error toast. Window is draggable and zones respond to hover/drag.
- **Window tools** (`windows-window-tools.html`): Workspaces (list, capture progress 2/4, launch progress 2/4, empty, failed-app error), window switcher strip (default, many, empty, unavailable), focus tools (pinned border + ticks/pill, opacity 65%, dimmer, elevated error, no target).
- **Mouse tools** (`windows-mouse-tools.html`): highlight/spotlight/crosshair plus off and secure-desktop error; mouse jump 3×2, 4×3, one-display empty and layout error; hot corners default/configured/empty/conflict.
- **Screen helpers** (`windows-accent-guide.html`): Quick Accent picker at 3, 8 and 25 symbols plus no-variants and blocked-window states; shortcut guide with search, empty search and unavailable error; on-screen keys with pressed state, hidden and unavailable.
- **Keyboard** (`windows-keys-remap.html`, `windows-keys-beyond.html`, `windows-snippets.html`): remap list/add/edit/recorder/conflict with drawn keyboard layers and free/used/Windows-owned/conflict states (empty drafts and recorder idle/unavailable states included); tap or hold, layers with on-screen mark, macro recorder/editor/playback, mouse buttons; snippet library, editor and `{input:Name}` form.

## Checks (scripts in $TMPDIR, not committed)

- `smoke.mjs`: 122 screen × state × theme/scale loads across 9 prototypes → 0 console errors, 0 external requests, 0 unlabeled buttons.
- `interact.mjs`: 102 mouse/DOM checks across all 9 prototypes → 102/102 passed, 0 console errors.
- `keyboard.mjs`: 34 keyboard-only checks → 34/34 passed, 0 console errors.
- `verify_fixes.mjs`: 39 checks for the fresh-review fixes (new empty/error states, keyboard switches and zone activation, tap-or-hold/macro recording, empty Play disabled, in-context toasts, overlay token values, F column layout) → 39/39 passed, 0 console errors.
- `journey.mjs`: zone journey × 3 repeats per direction/mode → all final states correct, 0 console errors.
- `capture.mjs`: 141 PNGs written to `design/screens/windows-*.png`; review link checker: 0 missing local links, 0 external URLs in prototypes or review page.

## Open questions (asked as A/B on the review page)

Q1 Zone editor direction (A Canvas / B Precision) — the main choice. Q2–Q7 default to A if not mentioned: workspace capture step-by-step (A) vs checklist (B); drag overlay hover labels (A) vs permanent sizes (B); mouse jump monitor thumbnails (A) vs flat grid (B); snippet input dialog (A) vs inline fields (B); macro step list + editor (A) vs timeline strip (B); accent default 8 symbols (A) vs 3 (B).

## Limits and status

Sample data only; no screen reader or real Windows tested. The list of Windows-owned chords (`Tab`, `F4`, `S`, `D`) is a hand-written sample — tasks 16/25/45 must verify it against Microsoft documentation and Windows APIs before using it in code. F theme tokens and the approved shared overlay token values are reused unchanged (`--ov-border`, `--ov-plate`, `--ov-scrim`, `--ov-bg`; label colours alias the approved plate/text). Preview-only mock-scene variables local to these prototypes — `--desk-1`, `--desk-2`, `--desk-3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border` — are listed here for approval and are not production F tokens. **Status: approved 2026-12-29** (user’s exact words: “Approval for all”; recorded in `design/approvals.md`; tokens in `plan/spec.md` Chosen design). Task 32 is `done` in `PLAN.md`; 24 rows are `approved`; review page `design/review-windows.html`; both directions are approved designs (A used by default where one direction is needed until chosen). No Blood UI code was written.

---

# Screen and clipboard tools — task 48 (approved 2026-12-29: user said “Approval for all”)

The design gate for the colour picker, ruler, text/QR extractor, zoom and draw, break timer, recorder, paste-as and AI paste, plus the Capture and Clipboard flows (spec A12/A12a). Nothing under `src/` changed for it. Every screen fits the approved **F, combined** shell (`suite-f.html`): tool pages are 960 × 660 with preview left (1.18fr) and controls right (1fr), switching to one column at 200% text; overlay scenes sit in 1040 × 680 desktop context; list screens use a master-detail or list + rail split. The approved shared overlay set from `suite-overlays.html` (toast, label, pill toolbar, selection, countdown, border) is reused with its exact token values; no new shell tokens or layouts were introduced.

## Open this first

- **`design/review-screen.html`** — the one review page: links every prototype, shows all 85 screenshots (every screen × every state in dark, plus light and 200% text per screen), explains what to decide and lists open questions Q1–Q7 as A/B.
- Interactive prototypes (self-contained, embedded fonts, no network):
  - `design/prototypes/screen-capture-a.html` — Capture flow A · Overlay strip
  - `design/prototypes/screen-capture-b.html` — Capture flow B · Workbench
  - `design/prototypes/clipboard-panel-a.html` — Clipboard A · Workbench
  - `design/prototypes/clipboard-panel-b.html` — Clipboard B · Quick list
  - `design/prototypes/screen-color.html` — Colour picker: loupe, editor, contrast check
  - `design/prototypes/screen-ruler.html` — Screen ruler: bounds, spacing, units
  - `design/prototypes/screen-extract.html` — Text & QR extractor
  - `design/prototypes/screen-zoom.html` — Zoom & draw toolbar, break timer
  - `design/prototypes/screen-recorder.html` — Recorder controls, countdown, recording, paused, failed
  - `design/prototypes/screen-paste.html` — Paste-as menu with preview, AI paste
- Screenshots: **85 PNGs** in `design/screens/screen-*.png` — 55 state shots in dark (one per state), plus light theme and 200% text per screen (15 + 15).
- Approvals: **15 new `waiting` rows** in `design/approvals.md` (not approved; no Blood UI code written).

## Capture flow — two directions, same job

Both start on the suggested 520 × 320 card and do the same job: capture a region → blur the name → add an arrow → copy → pin. Tool order, sizes and keys are shown in both. States in both: 1 Region, Selected, 2 Blur, 3 Arrow, 4 Copied, 5 Pinned, Protected content (black frame with shield notice and Try another region / Cancel).

- **A · Overlay strip** (`screen-capture-a.html`, 1040 × 680 desktop context): stays on the desktop. Selection rectangle (2px accent border, 8px handles, mono size tag) + a 44px pill strip with the tool order `1 Blur (B) · 2 Arrow (A) · 3 Copy (C) · 4 Pin (P)`; the size row swaps to Blur size 12/24/40 px or Arrow width 2/4/6 px; approved toast after copy; pinned card uses the approved 2px accent frame + 4px corner ticks; protected state shows a black frame with the shield notice and a disabled strip.
- **B · Workbench** (`screen-capture-b.html`, 960 × 660 F tool page): preview left (1.18fr), controls right (1fr). Numbered 5-step tool order (1 Region, 2 Blur, 3 Arrow, 4 Copy, 5 Pin) with keys, exact blur sizes 12/24/40 px and arrow widths 2/4/6 px, click-to-place on the preview, inline copied/pinned banners and the protected black-frame state with Try another region / Cancel.

### Journey timing and counts (headless Chrome 159, CDP input, automation round-trips included, 3 runs each)

| Direction | Mode | 5-step journey | Inputs | 3-run range | Result |
| --- | --- | --- | --- | --- | --- |
| A · Overlay strip | Mouse | select region (drag) → blur → arrow → copy → pin | 5 mouse actions (1 drag + 4 clicks) | 348–359 ms | Pinned card, blur and arrow verified |
| A · Overlay strip | Keyboard only | Enter → B → A → Ctrl+C → Ctrl+P | 5 actions / 7 physical key presses | 212–217 ms | Same final state; 0 console errors |
| B · Workbench | Mouse | click preview to capture → Blur tool + click preview → Arrow tool + click preview → Copy → Pin | 7 clicks | 298–309 ms | Pinned preview, blur and arrow verified |
| B · Workbench | Keyboard only | Enter → B → A → Ctrl+C → Ctrl+P | 5 actions / 7 physical key presses | 214–221 ms | Same final state; 0 console errors |

A needs 2 fewer mouse inputs (B trades the two extra clicks for click-to-place precision). The automation harness makes B's plain clicks slightly faster in wall-clock time than A's multi-event drag; every step answered well under 100 ms.

## Clipboard panel — two directions, same job

Both find the link copied yesterday (`bloodtoys — Pull requests · GitHub`, 46 chars), paste it as plain text (the link title is stripped to the bare URL) and pin it. States in both: Start, Found link (yesterday), Pasted as plain text, Pinned, Nothing copied yet, Item too large (1.24 GB vs the 8 MB preview/pin limit).

- **A · Workbench** (`clipboard-panel-a.html`, 960 × 660 master-detail): search + kind chips + Today/Yesterday list on the left (336px), full preview with metadata and the formatted → plain-text conversion on the right, fixed action bar — Paste as plain text (Ctrl+Shift+V), Pin it (Ctrl+P), Copy again, Delete.
- **B · Quick list** (`clipboard-panel-b.html`, 960 × 660 list + 308px rail): dense 46px Fluent rows with the 3 × 16px accent selection pill, narrow preview rail with compact metadata and key list, bottom action bar with keycaps. Double-click pastes; same chords.

### Journey timing and counts (3 runs each)

| Direction | Mode | Journey | Inputs | 3-run range | Result |
| --- | --- | --- | --- | --- | --- |
| A · Workbench | Mouse | click row → Paste as plain text → Pin it | 3 clicks | 232–235 ms | Plain-text banner + pinned badge verified |
| A · Workbench | Keyboard only | github (6 keys) → Ctrl+Shift+V (3) → Ctrl+P (2) | 3 actions / 11 physical key presses | 225–226 ms | Same final state; 0 console errors |
| B · Quick list | Mouse | click row → Paste as plain text → Pin it | 3 clicks | 234–239 ms | Plain-text banner + pinned badge verified |
| B · Quick list | Keyboard only | github (6 keys) → Ctrl+Shift+V (3) → Ctrl+P (2) | 3 actions / 11 physical key presses | 222–227 ms | Same final state; 0 console errors |

## One-direction screens

- **Colour picker** (`screen-color.html`): loupe (1040 × 680 desktop): 7 × 7 magnifier, 3 × 3 average, click any page block to sample, hex/RGB/HSL, contrast-on-white; states Sample, Picked & copied, Protected content (black). Editor (960 × 660): live HEX/RGB/HSL, recents, palette “Product blues” with 8 swatches, harmony suggestions; states Edit colour, Palette & harmony. Contrast check (960 × 660): live WCAG ratio computed from the two hex values, four AA/AAA badges, computed suggested fix (targets AA 4.5 : 1); states Pass, Fail.
- **Screen ruler** (`screen-ruler.html`, 1040 × 680 desktop): Bounds with draggable corner + arrow-key resize, Spacing (two 24px gaps + 40px margin), Units menu converting px ↔ pt ↔ mm ↔ cm live; Copy copies the current unit.
- **Text & QR extractor** (`screen-extract.html`, 960 × 660): boxed OCR lines with copyable result, decoded QR link with Open / Copy, and No text found state with three tips.
- **Zoom & draw** (`screen-zoom.html`, 1040 × 680 overlays): Frozen zoom with pen/highlighter/eraser, 4 colours, widths 2/4/8 px, Clear, zoom levels 1 / 1.5 / 2 / 3×; Live zoom lens (1.5×, follows pointer, Freeze); annotations draw by mouse drag or erase last stroke. Break timer uses the approved 104px countdown plate + 3px ring with Add 1 minute / Skip / End break and Break's over with Take 5 more / Dismiss.
- **Screen recorder** (`screen-recorder.html`): 960 × 660 controls page (Ready; Recording failed with the disconnected microphone “Yeti Nano” reason reused from suite F, Turn mic off / Retry / Open log) and 1040 × 680 live overlay (Countdown with approved plate + selection border; Recording and Paused with REC/PAUSED label and approved pill toolbar with timer, pause, mic, Stop).
- **Paste as & AI paste** (`screen-paste.html`): Paste-as menu over Notepad (1040 × 680) with 6 formats (Plain text, Markdown, JSON, Smart table, HTML, CSV file) each with a live preview and `↑↓` / digits / Enter / Esc; states Plain text, JSON, Smart table. AI paste (960 × 660 tool page) is off by default: state Off explains local-first; Consent shows the exact line “This will be sent to Anthropic (api.anthropic.com) using your own API key.” plus the 206 copied characters, task chips, provider/model and explicit Send; Result shows the answer with Paste result / Copy result / Discard and never pastes automatically.

## States required by the task

- Protected content (black): `screen-capture-a.html` and `screen-capture-b.html` (`protected`), also `screen-color.html` loupe (`protected`).
- No text found: `screen-extract.html` (`none`).
- Nothing copied yet: `clipboard-panel-a.html` and `clipboard-panel-b.html` (`empty`).
- Item too large: `clipboard-panel-a.html` and `clipboard-panel-b.html` (`large`).
- Recording failed: `screen-recorder.html` recorder (`failed`).

## Checks (scripts in $TMPDIR, not committed)

- `smoke.mjs`: 100 load combinations (55 states dark + light, high contrast and 200% text per screen) across 10 prototypes → 0 console errors, 0 external network requests, 0 unlabelled buttons, app frame sizes exact (507 interactive buttons inspected).
- `interact.mjs`: 182 mouse/DOM checks across all 10 prototypes → 182/182 passed, 0 console errors.
- `keyboard.mjs`: 115 keyboard-only checks (CDP key events only, including Tab-to-switch + Space) → 115/115 passed, 0 console errors.
- `bar.mjs`: 55 review-bar state chips clicked across all 10 prototypes → 55/55 passed, 0 console errors.
- `huge.mjs`: all 142 interactive controls across 15 screens stay reachable at 200% text → 0 issues.
- `journey.mjs`: both jobs × both directions × mouse/keyboard × 3 repeats → all final states verified, 0 console errors; ranges above.
- `capture.mjs`: 85 PNGs written to `design/screens/screen-*.png`; 0 console errors during capture.
- `links.mjs`: review page 205 local links OK, 0 missing, 0 external; 85 unique screenshots shown; 0 external resource refs in the 10 prototypes and review page.
- Blood gates unchanged (no product files touched): `blood check --frozen` ok, `blood lint` 0 findings, `blood test` 312/312.

Fixes found by real-input and visual checks: clipboard row clicks passed `data-v` instead of `data-id` (fixed in both clipboard prototypes, covered by interact + journey); recorder segmented buttons ignored `data-v` (fixed, covered by interact); clipboard B double-click now works across the row re-render (click-timing detection); ruler C key copied only with Ctrl (now plain C as its hint says); extractor OCR boxes are drawn on the actual text lines, the result has 7 lines matching 7 boxes and the QR sample is 29×29 Version 3 with matching labels; Capture A shows the card content in the Region/Select state, the suggested-card tag sits below the dashed box (and the hint pill moves to the bottom at 200%) and the protected-state hint no longer overlaps the disabled strip; Capture B's pinned preview sits in the padded preview stage; capture/recorder/zoom/extract/ruler/colour mock-screen content stays at fixed pixel size at 200% text while overlay chrome scales, so previews stay readable and never overlap.

Fresh-context review fixes (same model/variant, fresh reviewer): arrows in both Capture directions now end on the blurred name instead of crossing the email/phone line; Recorder paused `Esc Discard` discards instead of saving; AI paste consent `Esc` cancels without copying; Paste-as `Ctrl+Shift+V` pastes plain text; contrast `F` only applies to a failing pair and backgrounds are 4 presets mapped to 7–0 (matching the hint); Capture B shows “Blocked at step 1” when protected and keeps the Region step current/clickable in step 1; AI paste's secondary button reads “Copy instead” and fits; Break timer Dismiss now closes the overlay back to Zoom with a toast. All re-verified by the 172 interact / 113 keyboard checks, 100-load smoke, 142-control 200% reachability check and 85 recaptured screenshots.

Second fresh-context review pass (same model/variant, fresh reviewer, after commit `9294947`) found no blocking defects and 7 minor issues, all fixed: protected-content copy still mentioned a removed full-screen action (now “Try another region or cancel” in both Capture directions); Recorder hardcoded 1080p while showing a 1280×720 region / 2560×1440 full screen (the label now follows the mode: 720p / 1080p / 1440p); the colour editor toast covered recent swatches (moved to the top of the page, verified by hit-test); the clipboard Files chip counted 1 and hid the large file row (the large file shares type `files`; chip reads 2 and the filter shows both); the focused clipboard search box swallowed the advertised ↑↓ / Enter keys (arrows and Enter now work while search is focused); the clipboard A 200% toast could cover Delete clip after scrolling (toast moves to the top at 200%); disabled toolbar tools in the Capture A protected state looked enabled (disabled styling added to the shared overlay CSS, plus `prefers-reduced-motion` handling). Re-verified by 182 interact / 115 keyboard checks, 100-load smoke, 55 state chips, 142-control 200% reachability, 3-run journeys and 85 recaptured screenshots.

## Open questions (asked as A/B on the review page)

Q1 Capture flow direction (A Overlay strip / B Workbench). Q2 Clipboard panel direction (A Workbench / B Quick list). Q3–Q7 default to A if not mentioned: colour editor placement (A F tool page / B floating panel); ruler default units (A pixels first + one-key cycle / B remember last unit per app); paste-as format order (A Plain text first / B Smart table first for tables); AI paste consent scope (A ask on every Send / B ask once per app); break timer style (A full-screen block / B corner card).

## Limits and status

Sample data only; no screen reader or real Windows tested. Tool pages use the 960 × 660 F frame; overlay scenes use 1040-wide desktop context. F theme tokens (`--app-bg`, `--panel`, `--accent`, …) and the approved shared overlay token values (`--ov-bg`, `--ov-border`, `--ov-plate`, `--ov-label-*`, `--ov-scrim`, `--ov-toast-bg`, `--ov-accent*`, `--ov-warn*`) are reused unchanged; the preview-only mock-scene variables from task 32 (`--desk-1/2/3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border`) are reused as-is. **Status: approved 2026-12-29** (user’s exact words: “Approval for all”; recorded in `design/approvals.md`; tokens in `plan/spec.md` Chosen design). Task 48 is `done` in `PLAN.md`; 15 rows are `approved`; review page `design/review-screen.html`; both directions are approved designs (A used by default where one direction is needed until chosen). No Blood UI code was written.

---

# File, system and sharing tools — task 58 (approved 2026-12-29: user said “Approval for all”)

> First-pass record. The **Task 58 change pass** section at the end supersedes where they differ: chosen directions (Q1 A / Q2 B), Q6 base32 6×5 = 150 bits, Q8 hash memory, 110 states / 162 screenshots, the shared keyboard grammar and the updated checks.

The design gate for Bulk rename, the system editors (Hosts, Environment variables, Registry files), Peek, image resize & convert, Who is using this file, New from template, folder size & duplicates, the display & audio flyout, Keep awake & theme schedule, Shared PCs, the new launcher rows, the performance dock, extensions and PowerToys import / backup / restore (spec A12/A12a). Nothing under `src/` changed for it. Every screen fits the approved **F, combined** shell (`suite-f.html`): tool pages are 960 × 660 with preview left (1.18fr) and controls right (1fr), switching to one column at 200% text; list screens use a master-detail or list + 304–336px rail split; the launcher and flyout sit in 1040 × 680 desktop context and reuse the approved 680px launcher look from `suite-f.html` and the approved overlay surface tokens from `suite-overlays.html`. No new shell tokens or layouts were introduced.

## Open this first

- **`design/review-files.html`** — the one review page: links every prototype and every state, shows all 157 screenshots (every screen × every state in dark, plus light and 200% text per screen), explains what to decide and lists open questions Q1–Q8 as A/B.
- Interactive prototypes (self-contained, embedded Selawik + Cascadia Mono, no network):
  - `design/prototypes/files-rename-a.html` — Bulk rename A · Workbench
  - `design/prototypes/files-rename-b.html` — Bulk rename B · Review sheet
  - `design/prototypes/system-editors-a.html` — System editors A · Workbench (Hosts, Environment, Registry)
  - `design/prototypes/system-editors-b.html` — System editors B · Live diff (Hosts, Environment, Registry)
  - `design/prototypes/files-peek.html` — Peek · Preview window
  - `design/prototypes/files-image.html` — Image resize & convert
  - `design/prototypes/files-locksmith.html` — Who is using this file
  - `design/prototypes/files-new.html` — New from template
  - `design/prototypes/files-disk.html` — Folder size map & duplicate files
  - `design/prototypes/system-display-audio.html` — Display & audio flyout
  - `design/prototypes/system-awake-theme.html` — Keep awake & theme schedule
  - `design/prototypes/system-shared.html` — Shared PCs: pairing, layout, connection states
  - `design/prototypes/files-launcher.html` — Launcher rows: service, process, registry key, terminal, WinGet and perf
  - `design/prototypes/files-dock.html` — Performance dock on each edge
  - `design/prototypes/files-extensions.html` — Extensions: list, permission question, extension stopped
  - `design/prototypes/files-backup.html` — Import from PowerToys, backup and restore
- Screenshots: **157 PNGs** in `design/screens/files-*.png` — 105 state shots in dark (one per state), plus light theme and 200% text per screen (26 + 26). Frame sizes are exact: 960 × 660 for tool pages, 1040 × 680 for desktop scenes.
- Approvals: **26 new `waiting` rows** in `design/approvals.md` (65 `waiting` rows in total with tasks 32 and 48; none approved by an agent; no Blood UI code written).

## Bulk rename — two directions, same job

Both open on 40 photos from `Iceland 2024` (`IMG_2041.jpg` … `IMG_2080.jpg`) and run the same job: Date taken (`$YYYY-$MM-$DD`) + Counter (`${start=1;increment=1;padding=3}`) → `2024-06-14 001.jpg` …, two name clashes (`2024-06-14 009.jpg` and `2024-06-14 022.jpg` already exist in the folder), one locked file (`IMG_2074.jpg` open in Photos), 37 renamed, 3 skipped, Undo restores every name. Both start with nothing written and turn the problem rows off before writing; both show cancelled half-way (18 of 37; 19 untouched) and thousands of files (12,480 files, virtual list, preview computed in 38 ms).

- **A · Live workbench** (`files-rename-a.html`, 960 × 660 F tool page): preview left (old → new table with status, filter chips All 40 · Problems 3, tick buttons to skip/include), recipe and problems right (rules with switches, problem list with exact old → new and reason, Rename button, applied/undo). Enter renames immediately after the preview.
- **B · Review sheet** (`files-rename-b.html`, 960 × 660 list + 304px rail): full-width table, five-step strip (Select · Recipe · Check · Write · Undo), rail with recipe/check/write; “Write 37 changes…” opens a separate write confirmation sheet listing the exact changes and the undo promise; Enter confirms. One extra step for an explicit write sheet.

### Keyboard-only job, both directions (headless Chrome 159, CDP key events, 3 runs each)

| Direction | Keyboard steps | Physical keys | 3-run range | Result |
| --- | --- | --- | --- | --- |
| A · Workbench | `P` problems (3 rows) → `P` all → `↓ ↓` row 3 → `Space` skip → `Space` include → `Enter` rename → `Ctrl+Z` undo | 8 actions / 9 keys (`Ctrl+Z` = 2) | 342–366 ms | 37 renamed, 3 skipped, undo restored all 40; 0 console errors |
| B · Review sheet | `P` → `P` → `↓ ↓` → `Space` → `Space` → `Enter` write sheet → `Enter` confirm → `Ctrl+Z` undo | 9 actions / 10 keys | 384–419 ms | 37 renamed, 3 skipped, undo restored all 40; 0 console errors |

Mouse job: A 6 clicks (Problems, All, tick, tick, Rename, Undo) in 1025–1055 ms; B 7 clicks (one extra for the write sheet confirm) in 1206–1234 ms. Timings include automation round-trips; input counts are the like-for-like comparison. Slow/awkward steps: none in the key path; the write sheet in B costs one extra Enter and shows focus-free confirmation copy. Arrow keys move the selected row; Space toggles skip/include only on valid rows; problem rows ignore Space and stay off.

## System editors — one shared pattern, two directions

One shared pattern for **Hosts** (`C:\Windows\System32\drivers\etc\hosts`), **Environment variables** (`HKCU\Environment` · User `Path`) and **Registry files** (`setup-workstation.reg`): list → edit → **changes to be written** → admin prompt (BloodToys explains, then the Windows UAC sample) → result → restore. States in both prototypes: Hosts list, Hosts edit, Env PATH edit, Registry compare, Changes (A sheet / B full diff), Admin prompt, Windows asks, Result, Restore, and the restored list. The shared code states that opens without admin and asks only on save, everything not understood stays byte for byte (comments, spacing, tabs, line ends), written as UTF-8 **without** a BOM; the changes sheet shows the exact diff, backup first, and “31 other lines stay byte for byte”.

- **A · Workbench** (`system-editors-a.html`, 960 × 660 F tool page): list and edit in place; the form validates IPv4/IPv6 and names; the Pending changes card opens a dedicated “Changes to be written” sheet, then the two-step admin flow, result card with Restore previous hosts, and restore confirmation. Env shows the PATH editor (one row per folder, reorder, missing/duplicate/unsafe badges, `REG_EXPAND_SZ` kept, 32,767 limit, 2,048 warning for old programs) and its staged change; Registry shows the raw `.reg` text beside Compare with this PC (New 2 · Changed 1 · Same 1 · Deleted 0) with sensitive-place warnings (Run key sign-in, .md file type) and “viewing never writes”. Reviewing from Environment or Registry opens the same changes sheet in that context.
- **B · Live diff** (`system-editors-b.html`, 960 × 660 editor left + live changes right): the exact changes to be written update on every edit with one Write button; Ctrl+Enter opens a full-file diff with every context line; same admin prompt, Windows asks, result and restore states. Registry and Env reuse the same live diff and changes sheet.

### Hosts job done by keyboard only in both directions (3 runs each)

Job: switch off `0.0.0.0 ads.example.com`, add `10.10.0.5 intranet.contoso.local`, review changes, pass BloodToys' admin prompt and the Windows prompt, reach result, restore the 14:32 backup.

| Direction | Keyboard steps | Physical keys | 3-run range | Result |
| --- | --- | --- | --- | --- |
| A · Workbench | `↓` ads row → `Space` off → `A` add → type `10.10.0.5` → `Tab` → type `intranet.contoso.local` → `Enter` add → `Ctrl+Enter` changes sheet → `Enter` BloodToys prompt → `Enter` Windows asks → `Enter` Yes → `R` restore → `Enter` confirm | 13 actions / 43 keys (9 IP + 22 host chars; `Ctrl+Enter` = 2) | 1705–1745 ms | 2 changes written, restored to 4 original entries; 0 console errors |
| B · Live diff | same keys (`Ctrl+Enter` opens the full-file diff instead of a sheet) | 13 actions / 43 keys | 1656–1738 ms | 2 changes written, restored to 4 original entries; 0 console errors |

Mouse + typed keys on the same Hosts job: A 11 clicks + 31 typed characters (3065–3097 ms); B 10 clicks + 31 typed characters (2946–2966 ms) — one fewer click because B writes straight from its live diff pane. The admin modal explains exactly what the one-time helper writes and that the helper exits; the Windows UAC dialog is a labelled sample showing “BloodToys · Verified publisher BloodToys · Hard drive on this computer”. No raw elevation happens when only viewing or editing; Cancel / No return to the changes view without writing.

## One-direction screens

- **Peek** (`files-peek.html`, 1040 × 680 desktop): Explorer sample + floating preview window. States: Picture (mountains SVG, 6000×4000 metadata), PDF (rendered booking page, page 1 of 4), Code (`settings.json` highlighted), Folder (1,284 files, size bar by kind), Unsupported (`.blend` shown as hex + explanation), Cloud-only (`Q3 plan.docx`, 0 bytes on disk, never downloads silently; explicit Download and preview button), Access denied (permission message + Try again + link to Who is using this file). Keys: ← → move through files, Ctrl+C copy, Enter open, Space/Esc close, Space again reopen.
- **Image resize & convert** (`files-image.html`, 960 × 660): before/after preview left, presets/size/fit/fill/stretch/format/target/details right. States: Resize & convert (12 photos, WebP 1920 → “Converted 1920”), Target size under 500 KB (468 KB at quality 72; met), Transparent → JPEG (background chooser White/Black/Brand blue, “JPEG cannot store transparency”, Keep PNG or Convert), Target not reachable (under 40 KB at 1920 px — smallest 96 KB; offers 1280 px → 44 KB or keep 96 KB), Batch cancelled half-way (88 of 240, originals safe, Resume remaining 152 or Remove 88 copies). No silent metadata loss: orientation corrected, metadata/location removal shown.
- **Who is using this file** (`files-locksmith.html`, 960 × 660): First answer 180 ms via Restart Manager + deeper child-process scan note. States: Locked (EXCEL.EXE PID 12844 + OneDrive.exe PID 7612, user, window titles, how each uses the file and which files; Go to window / Ask to close / End program… / Retry deletion / Copy details; system processes and BloodToys protected), Close requested (waiting for Excel save prompt; live update note), Freed (no holders; Retry deletion → Recycle Bin), Nothing selected, Folder 100,000 files scanning (progress 48,210, Cancel, time limit, never hangs), Network file (remote users cannot be seen; local view only).
- **New from template** (`files-new.html`, 1040 × 680 desktop): small menu at the pointer listing four templates from `%APPDATA%\BloodToys\templates\` (Meeting notes, Weekly report, Invoice, Project plan). States: Menu at the pointer (arrow keys + Enter/Esc, templates folder + Import from PowerToys footer), Fill variables (`{date}` `{folder}` `{counter}` `{user}` with live result name and free-name check), Name exists → counter moves (Invoice 01 exists → 02, never overwrites), Created → rename now? (new file row in Explorer, Rename now… opens Bulk rename, Keep this name, Open).
- **Folder size map & duplicate files** (`files-disk.html`, 960 × 660; two screens): Folder size states Scanning live (590,815 files · 105 GB so far = 46% · 19 s elapsed · 19 no-access folders so far; Stop), Done sorted tree (1,284,410 files · 228 GB in 42 s · 41 no-access folders; filters kind/age working, selectable folders, no-access counted, hard links once, links not followed, cloud-only 0 B), Access denied counted (3 named folders, sizes unknown not zero), Cancelled half-way after 19 s at 46% (590,815 files, ~105 GB partial, remaining ~23 s, Resume or discard). Duplicates states Groups & keep rules (4 groups · 9 copies · 5 removable, 11.3 MB can be freed; one kept copy locked per group, checkboxes, keep rules actually move the kept copy per group, removal Recycle Bin vs hard link explanation), Confirm removal (selection carried through from the list, copies list, byte check before deleting, 7.1–11.3 MB freed, Recycle Bin or replace with hard links — E: copy falls back to Recycle Bin across volumes), What was skipped (38 cloud-only files not downloaded, 214 hard links, 3 empty files, excluded program/Windows/VCS folders).
- **Display & audio flyout** (`system-display-audio.html`, 1040 × 680 desktop): Display states Brightness & controls (slider per monitor + one for all keeping differences, only reported controls, built-in contrast explains not supported, DDC/CI newest value max 10/s, profiles/rotation/refresh), Not supported · why (DELL U2720Q DDC/CI off/dock or HDR, retry; only supported control shown), Input switch · 15 s guard (asks first, returns to DisplayPort after 15 s, colour profiles). Audio states Output, mic & per-app (microphone read back from Windows; push-to-talk and mute hotkey; output devices; “Set default device” uses an undocumented Windows call and is off by default behind a check that fails cleanly; separate calls device; volume per app rows), Microphone muted (all microphones, new mics inherit mute, tray icon + optional on-screen mark hidden in full screen by option).
- **Keep awake & theme schedule** (`system-awake-theme.html`, 960 × 660; two screens): Awake states Until 23:00 · time left (18:46 now → 4 h 14 min left, timeline, display on, battery floor 20%, tray + CLI), While app or download runs (HandBrake.exe + Downloads folder, battery 51%, Modern Standby 5-min caveat), Weekly schedule (Mon–Fri 08:00–18:00 grid, next event Mon 08:00, one timer not poll). Theme states Fixed hours (dark 19:00 → 07:00, at 14:32 next light switch 07:00 in 16 h 28 min, apps+Windows, wallpaper per theme, never during full screen, manual switch pauses), Sun times · typed place (Utrecht, NL computed locally 08:47 / 16:36 with offsets, next dark 16:06 in 1 h 34 min, no network/location access, polar fallback), Paused by hand (manual switch at 14:20, next planned change 19:00 in 4 h 28 min, resume or toggle now).
- **Shared PCs** (`system-shared.html`, 960 × 660; three screens): Pairing states Show code on this PC (8 groups of 4 hex characters = 32 hex chars = 128 random bits, e.g. 9F3A–C71D–4E8B–2A60–7D15–B9C4–03E6–8A2F, valid 4:32, one use, HMAC over both fingerprints + role), Enter code from other PC (8 groups, role in the proof), Code does not match (man-in-the-middle check failed, nothing trusted, code spent), Paired · pinned (DESKTOP-7K2 fingerprint, 2 of 4 PCs, non-exportable private key). Layout states Two PCs side by side, Four PCs · 2 × 2 (monitors per PC, drag/select, wrap, hold Ctrl to cross, no crossing in full screen, lock hotkey), Locked to this PC (Ctrl+Alt+Space unlocks). Connection states Connected · encrypted (mutual TLS 1.3, pinned certificate, 4 ms, ECDHE+AES-GCM, one PC in control, rules), Connection lost · released (all keys/buttons released within 1 s, pointer back, panic hotkey), Public network · blocked (CoffeeShop public Wi-Fi, listener closed, no firewall hole, private profile local subnet only).
- **Launcher rows** (`files-launcher.html`, 1040 × 680 desktop; approved 680px Fluent look): Provider rows screen states Service (`: spooler` — state, Start/Restart via one-time helper), Process (`: excel` — PID, memory, window, Go to window / End task asks), Registry key (`: hkcu\environment` — read only badge, browse/copy/open in regedit), Terminal profile (`: terminal` — Windows Terminal profiles), WinGet (`winget install 7zip` — explicit prefix only, Update/Install); Perf rows screen (`perf`): grown panel to 600px showing CPU, Memory, Disk, Network, GPU, Battery with bars and the top five programs, updated each second only while visible.
- **Performance dock** (`files-dock.html`, 960 × 660): desktop preview with the dock on Top, Right, Bottom and Left edges (four states); controls for reserve space (SHAppBarMessage + crash guard) vs float, both/primary monitor, hide by itself (off by default), compact/normal, nine items (clock, launcher, pinned apps, performance, now playing, timers, clipboard, microphone, battery) with checkboxes and move up/down, and the cost promise (below 0.3% CPU and 5 MB more memory; nothing measured while covered, locked or display off).
- **Extensions** (`files-extensions.html`, 960 × 660; three screens): Extensions states Installed extensions (four extensions with plain-word permissions; switches; folder path; limits 20 ms/keystroke, 2 s/action, 32 MB; three failures switch off) and Changed file · review again (main.lua changed → switched off until reviewed, no raw keyboard/elevation ever). Permission question states Permission question (Pomodoro asks: clipboard, 1 MB own storage, toast, timers while visible; Allow / Allow once / Deny; asked again if a file changes) and Denied · stays off. Extension stopped states Stopped · 20 ms keystroke (Pomodoro took 41 ms; its row is replaced while the other results stay), Switched off after 3 failures (three dated failures; files unchanged; Show log, Review & turn on).
- **Import from PowerToys, backup & restore** (`files-backup.html`, 960 × 660; three screens): Import states What PowerToys has (7 tools with Imports / Imports · differs / No match; PowerToys running warning; per-tool checkboxes; nothing in PowerToys' files changed), Review programs & addresses (C8: wt.exe, notepad.exe, GitHub address, Awake CLI entry ignored; nothing active until allowed), Imported (6 tools, Light Switch no match, turn off FancyZones/Keyboard Manager there). Backup states Choose what to include (5 sections + clipboard history and keys/certificates left out on purpose and said in the file; atomic write; destination) and Backup saved (184 KB file, included/left out/not encrypted). Restore states List of differences (Changed 4 · New 2 · Removed 1 · Same 31; item-by-item; back up now first; all-or-nothing; removed snippet called out) and Restored · all or nothing (7 changes applied together, pre-restore backup kept, launcher hotkey now Ctrl+Space).

## States required by the task

- Nothing selected: `files-rename-a.html` & `files-rename-b.html` (`empty`), `files-locksmith.html` (`empty`).
- Thousands of files: `files-rename-a.html` & `files-rename-b.html` (`thousands`, 12,480 files), `files-disk.html` `sizes` (`scanning` 590,815 files at 46%, `done` 1,284,410 files).
- Access denied: `files-peek.html` (`denied`), `files-disk.html` `sizes` (`denied`, 3 folders counted not opened).
- Cloud-only file: `files-peek.html` (`cloud`), `files-disk.html` `dupes` (`skipped`, 38 cloud-only files not downloaded).
- Cancelled half-way: `files-rename-a.html` & `files-rename-b.html` (`cancelled`), `files-image.html` (`cancelled`), `files-disk.html` `sizes` (`cancelled`).

## Checks (scripts in $TMPDIR, not committed)

- `smoke.mjs`: 183 load combinations (105 states dark + light, high contrast and 200% text per screen) across 16 prototypes → 0 console errors, 0 external network requests, 0 unlabelled buttons, exact frame sizes (987 buttons inspected).
- `bar.mjs`: 250 clicks on review-bar screen/state/theme/scale chips → 0 failures, 0 console errors.
- `interact.mjs`: 85 mouse/DOM checks across all 16 prototypes (including 15 regression checks for review findings) → 85/85 passed, 0 console errors.
- `keyboard.mjs`: 30 keyboard-only checks (CDP key events only, including Tab between 8 code groups, Space, Enter, Esc, arrow keys, Ctrl+C, Alt+↓, focus retention across re-renders) → 30/30 passed, 0 console errors.
- `journey.mjs`: 16 end-to-end runs — rename and system-edit jobs × both directions × keyboard-only × 3 repeats (12) + mouse journeys × both directions (4) → all final states verified, 0 console errors; timings and key/click counts above.
- `huge.mjs`: all 1,147 interactive controls across all 105 states at 200% text stay reachable (inside app or an ancestor scroller), 0 zero-size controls, 0 app/body horizontal overflow.
- `capture.mjs`: 157 PNGs written to `design/screens/files-*.png` (105 states + 26 light + 26 200%); 0 console errors during capture.
- `links.mjs`: review page 419 links, 0 missing, 0 external; 157 images, 157 unique, 0 broken; no duplicate ids, no body overflow; 0 external resource refs in the 16 prototypes and review page.
- Blood gates unchanged (no product files touched): `blood check --frozen` → `ok: check`; `blood lint` → `ok: 0 lint findings`; `blood test` → `ok listed=0 picked=312 executed=179 passed=312 failed=0 skipped=0 refused=0 cached=133`.

## Decisions / deviations

- F shell fit: tool pages 960×660 (preview 1.18fr / controls 1fr; one column + scroll at 200% text); list screens use a full-width table + 304px rail or master-detail; launcher/flyout/Peek/New use 1040×680 desktop context with approved overlay tokens and the approved 680px Fluent launcher look. `perf` rows grow the launcher panel to 600px so all six counters and top five programs are visible without scrolling (Q7 offers keeping 460px + scroll instead).
- Bulk rename: A adds no extra confirmation step (preview is the confirmation), B adds the write sheet (one Enter / one click more) for an explicit confirmation; both derive names and problems from the same rule model, including rule switches (date off → 39 change, counter off → all clash). Problem rows ignore Space and stay off; valid rows can be skipped/re-included by click or Space; a small shared focus keeper keeps keyboard focus on the same control across prototype re-renders.
- System editors: Hosts pending changes are extracted from the entry list; Env and Registry reuse the same changes sheet/admin/result/restore flow in their own context; the Windows UAC dialog is explicitly labelled a sample (BloodToys never sees the password); no real elevation occurs while viewing/editing. Restore keeps the current file as a backup and returns to the editor with a “Restored.” banner. Env defaults to the merged “New program” view with per-row origin; User/System filter it. Pure JS IPv4/IPv6 validator (no network/URL call). Toasts are pointer-events:none so they never block clicks.
- Image: target-not-reachable state offers 1280 px/44 KB or keep 96 KB instead of pretending success; format selection drives preview/CTA/output/toasts in all states including transparency (PNG/WebP keep alpha, no background needed). Cancelled batch keeps finished files with resume/remove copies (Q4).
- Peek: global keys ignore focused buttons/links/inputs (Space/Enter activate the focused control instead of toggling the preview); arrows always move through files in Explorer order (PDF copy says so).
- Display & audio: “All monitors” applies the same delta to both brightness values; output rows are preview-only until “Set default device” is enabled for the session (off by default, session-only); the muted tray keeps volume and battery and adds the red mic-off indicator.
- Shared PCs: pairing code is 8 groups of 4 hex characters = 32 hex chars = exactly 128 random bits; 8 code inputs; proof text unchanged. Layout selectable by click, lock hotkey shown.
- Folder size & duplicates: default largest-first with working kind + age filters; scanning/cancelled/done counts aligned to 46% = 590,815 files / 105 GB / 19 s → 1,284,410 files / 228 GB / 42 s; duplicate counts and freed size computed from data (4 groups, 9 copies, 5 removable, 11.3 MB); keep rules actually move the kept copy; unticked selection carries into confirm; hard links same-volume only with the E: PDF copy falling back to Recycle Bin.
- Awake & theme: one consistent “now” (18:46 awake, 14:32 theme); time-left and next-event numbers match that clock in every state; “Follow Night light” explains why fixed hours are shown.
- Dock: desktop preview items are icon-first so all nine fit the 440px preview; rows are draggable (HTML5 DnD) and selectable for Alt+↑↓; no new tokens.
- Extensions: stopped-launcher sample rows are clearly Unit Converter and Clipboard Notes; permission question and list re-use the same plain-word permission set. Backup/import: done summary derived from chosen tools and allowed programs/addresses; Enter triggers the state's primary action and Esc backs/cancels; import selections survive review → done.
- Preview-only mock content (SVG photo/PDF page/logo, Explorer/UAC/launcher/desktop scenes) is sample interface content inside the prototypes; preview-only variables from task 32 (`--desk-1/2/3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border`) reused as-is; no production tokens added; `plan/spec.md` Chosen design untouched until user approval.
- Temp build sources and test scripts live in `$TMPDIR/opencode/t58/` (not committed). Prototypes were generated from a shared base CSS/JS + per-prototype source with embedded fonts, then tested with headless Chrome 159 CDP scripts.

## Fresh-context review fixes (one fresh subagent, same model/variant)

23 defects were confirmed and all were fixed, re-verified with new regression checks, screenshots recaptured and the review page updated:
1. Duplicate removal re-ticked an unticked copy on entering confirm → selection carries through confirm/back.
2. Env/Registry write flows never reached a Saved/Result view and restore banner not shown → saved + restored panes added for Env and Registry.
3. IPv6 rejected and invalid IPv4 (999.999.999.999) accepted; checks card hardcoded green → pure IPv4/IPv6 validator in both editors, checks derived from form/error state.
4. Backup Enter did nothing in several states, Esc only toasted, import result ignored choices/claimed 2 addresses → Enter clicks primary action, Esc backs/cancels, import selections/allowlist survive the flow, done summary derived from them (3 programs + 1 address in review; ignored Awake CLI only in the note).
5. PLAN row 58 still todo → fixed during close.
6. Enter Done hint no-op in rename A/B applied/cancelled and editors result → Enter now shows the Done toast.
7. Editors A toast never rendered (Open in regedit/Done/empty review invisible) → toast node added; toasts are pointer-events:none so they cannot block clicks.
8. Sheet/live “what this will do” copy claimed both changes when only one staged, B said “2 entries pending” → derived from pending changes/entries.
9. Image transparent→JPEG format control broken and After card stayed preset format → format drives preview, background chooser, CTA, output and toasts; format changes update After card and summary.
10. Peek Space on focused button closed preview; PDF copy said arrows turn pages → global keys ignore focused buttons/links/inputs; PDF copy now says arrows move to the next file.
11. All-monitors slider didn't move both alike, default device row moved badge while “off by default”, muted tray lost battery/volume → All applies the same delta to both, output clicks blocked until session-enabled, tray always shows volume/battery plus mic state.
12. Pairing code had only ~83 bits while labelled 128 → 8 groups of 4 hex chars (32 hex = exactly 128 bits), 8-group keyboard entry, Q6 options corrected (A 8×4 hex = 128 bits / B 6×5 base32 = 150 bits).
13. Duplicate headings said 6 groups/2.4 GB and “6 originals” while 4 groups/~11 MB listed → all counts and freed size computed from data (4 groups, 9 copies, 5 removable, 11.3 MB; updates with selection).
14. Folder-size scanning 46% showed 186 GB/412,880 files vs done 228 GB/1.28 M/42 s and cancelled same 412,880 after 38 s → aligned to 46% = 590,815 files / 105 GB / 19 s, cancelled at 19 s (~105 GB, ~23 s remaining), done 1,284,410 / 228 GB / 42 s.
15. Locksmith closing OneDrive showed Excel's copy and cancelling folder scan jumped to the locked workbook → closing copy/actions follow the asked holder, OneDrive close/end leaves Excel listed, folder scan cancel stays on the folder with a cancelled half-way view + Resume.
16. Awake/theme time arithmetic wrong → recomputed from one consistent now (18:46 awake, 14:32 theme); awake 4 h 14 min left; hours next light 07:00 in 16 h 28 min; sun next dark 16:06 in 1 h 34 min; paused next 19:00 in 4 h 28 min; timelines aligned.
17. Env scope segment pressed state broken and did not filter → default “New program” merged view, User/System filter rows, arrows move among visible rows.
18. Folder-size age filter dead and “Sort any column” claim with no sort control → age filter implemented (> 1 yr → Windows, Documents, Pictures), misleading sort claim removed.
19. Keep-rule buttons did not move kept copies → applyRule moves the kept copy in each group (oldest/newest/shortest/preferred folder) and re-ticks removable copies.
20. Dock claimed “drag or Alt+↑↓” without drag or selection tracking → rows selectable by click/focus, Alt+↑↓ moves the selected item, HTML5 drag-and-drop reorders rows; move buttons update selection.
21. Extensions stopped launcher rows attributed focus command to Unit Converter and gave Pomodoro sliders icon → rows corrected (Convert 42 cm belongs to Unit Converter with sliders icon; Clipboard note row with clipboard icon).
22. New from template Esc toasted closed while menu stayed → Esc now closes the menu (reopen button/Enter) and Enter/Space reopens.
23. Launcher Ctrl+Shift+Enter regedit hardcoded HKCU\Environment → uses the selected registry row.

## Open questions (asked as A/B on the review page)

Q1 Bulk rename direction (A Workbench / B Review sheet — main choice). Q2 System editors direction (A Workbench / B Live diff — main choice). Q3–Q8 default to A if not mentioned: Peek close key (A Space toggles + Esc closes / B Space opens only, Esc closes); image batch after cancel (A keep finished + resume/remove record / B auto-remove partial copies); folder size default view (A largest first + visible filters / B remember last sort and filters); Shared PCs code format (A 8 groups of 4 hex = 128 bits / B 6 groups of 5 base32 = 150 bits); launcher perf height (A grows to 600px showing all counters + top five / B keep 460px and scroll); extension permission memory (A ask on enable and on any file change / B remember Allow until file hash differs).

## Limits and status

Sample data only; no screen reader or real Windows tested. F theme tokens (`--app-bg`, `--panel`, `--accent`, …) and the approved overlay tokens (`--ov-bg`, `--ov-border`, `--ov-plate`, `--ov-label-*`, `--ov-scrim`, `--ov-toast-bg`, `--ov-accent*`, `--ov-warn*`) are reused unchanged; preview-only mock-scene variables from task 32 (`--desk-1/2/3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border`) are reused as-is. Sample interface content (SVG photo/PDF page/logo, Explorer windows, UAC dialog, launcher rows, desktop wallpaper) is local mock content, not production tokens. **Status: approved 2026-12-29** (user’s exact words: “Approval for all”; recorded in `design/approvals.md`; tokens in `plan/spec.md` Chosen design). Task 58 is `done` in `PLAN.md`; all 26 rows are `approved`; review page `design/review-files.html`. No Blood UI code was written.

---

# Task 58 change pass — recorded picks and the dual-audience keyboard layer (2026-12-29, awaiting final approval)

This is a change pass on the approved shell (`F`) prototypes; it is **not final approval**. `design/approvals.md` rows stay `waiting` and task 58 stays `needs user approval`. The temporary reference draft `design/dual-audience-proposal.html` was only used to port the interaction ideas; it was moved out of the repo to `$TMPDIR/opencode/t58/reference/` and is not staged or committed.

## User picks recorded (change pass)

- Q1 Bulk rename: **A · Workbench** (chosen).
- Q2 System editors: **B · Live diff** (chosen).
- Q3 Peek close key: **A** (`Space` toggles, `Esc` also closes).
- Q4 Image batch cancel: **A** (keep finished files + resume/remove copies; originals untouched).
- Q5 Folder size default: **A** (largest first + visible kind/age filters).
- Q6 Shared PCs pairing code: **B** (6 groups × 5 base32 characters = 30 chars, 150 bits).
- Q7 Launcher perf height: **A** (grows to 600 px so all 6 counters + top 5 show without scrolling).
- Q8 Extension permissions: **B** (remember Allow until a file hash changes; ask again only when the hash differs).

The chosen prototypes were updated to match these picks; the unchosen alternatives (`files-rename-b.html`, `system-editors-a.html`) remain available and receive the shared keyboard layer.

## What changed on the chosen prototypes

- **Bulk rename A · Workbench** (`files-rename-a.html`):
  - visible filter input in the preview ( `/` focuses it; `Esc` clears and returns focus to the list; typing `j`/`k`/`:` stays text; `Ctrl+J`/`Ctrl+K` move selection underneath while the input stays focused; filtering combines with Problems);
  - **Regex :s** chip / `:s` or `:r` switches the recipe to an <code>s/pattern/replacement/</code> editor with live validation and live preview (new state `regex`; default `s/IMG_(\d+)/2024-06-14_$1/` gives 39 will change, 1 locked);
  - **CLI** chip (also `:cli`) copies the equivalent `bloodtoys rename --date --pad 3 *.jpg` or `bloodtoys rename --expr "…" *.jpg` and shows it in a toast;
  - hidden `:` command bar: `:w` applies/writes, `:u` undoes, `:p` Problems, `:a` All, `:r`/`:s` regex, `:rename` back to preview, `:cli` copy; new state `command` shows the overlay over the preview; Enter and Ctrl+Enter both apply/commit.
- **System editors B · Live diff** (`system-editors-b.html`):
  - **Enter** and **Ctrl+Enter** write/commit directly from the edit states to the BloodToys admin prompt (12 actions / 42 physical keys on the Hosts job, one fewer Enter than the sheet path); the raw full-file diff is one key away via `r`, `:r` or the **Raw diff :r** chip (state relabelled Raw full-file diff; new state `command` shows the overlay);
  - `/` opens the transient filter bar: filters Hosts entries, PATH rows or registry file lines (Esc clears); `Ctrl+J`/`Ctrl+K` move the selection while the filter input stays focused; typing in the filter never triggers `a` (Add entry);
  - **CLI** chip copies `bloodtoys hosts apply --atomic --backup` / `bloodtoys env path add "C:\Tools\ripgrep" --scope user --atomic --backup` / `bloodtoys reg import setup-workstation.reg --backup`;
  - `:hosts`, `:env`, `:reg` jump within the editor; `:rename` jumps to Bulk rename A; `:w` writes/commits; `:u`/restore; `:cli` copies.
- **Peek** (`files-peek.html`):
  - **Hex / Raw** chip and `h` toggle the byte view for picture, PDF, code and unsupported files (new state `raw`), with clear no-bytes messages for folder, cloud-only and access-denied files; `y` copies the file path;
  - **Send to** handoff chips open the real prototypes with the previewed file context: Resize image → `files-image.html?screen=image&state=resize`, Bulk rename → `files-rename-a.html?screen=rename&state=preview`, Who is using this file → `files-locksmith.html?screen=locksmith&state=locked`; **CLI** chip copies `bloodtoys peek …`;
  - `/` filters the Explorer file rows and selects the first match; `Ctrl+J`/`Ctrl+K` keep moving files while the filter input is focused; `:h`/`:r` raw, `:copy`, `:q` close, `:rename`/`:resize`/`:lock` handoffs; Q3 A `Space`/`Esc` behaviour unchanged.
- **Shared PCs** (`system-shared.html`), Q6 B:
  - pairing code now **6 groups of 5 base32 characters** (`A–Z`, `2–7`), 30 chars = **150 random bits** (e.g. `K7QFM – 3M2XW – VDRTH – WA4TP – KQ2EJ – 7XJMC`), 6 code inputs maxlength 5; mismatch sample last group `7XJMD`; security copy says “At least 128 random bits from CNG (150-bit base32 code here)”; new-code toast uses 6 base32 groups; CLI chip (`bloodtoys shared pair --show` etc.);
  - layout selection moves with `j`/`k` and `Ctrl+J`/`Ctrl+K`, `Space` toggles wrap, `:` commands `:pair`, `:layout`, `:connect` jump screens, `Esc` steps back (enter-code/mismatch → show-code, locked → two, lost/public → connected).
- **Extensions** (`files-extensions.html`), Q8 B:
  - copy and state labels reflect “Allow is remembered and checked against the file hash; only when the hash differs does BloodToys ask again”: list note, Changed file review (“main.lua hash changed on disk … hash no longer matches the version you allowed”, badge “hash changed”), permission explanation (Allow remembers file hash / Allow once / Deny) and allow toast; CLI chip (`bloodtoys extensions list --review` etc.); `j`/`k` + `Ctrl+J`/`Ctrl+K` move extension selection, `Space` toggles the selected extension, `/` filters, `:` runs `:list`, `:review`, `:permission`, `:w`/allow, `:u`, `:deny`, `:cli`.
- **Launcher rows** (`files-launcher.html`): new state `quick` shows direct tool quick actions after `:`: `:awake 2h` (runs `awake --time-limit 120 --display-on`), `:rename` (Bulk rename on the current Explorer selection, 12 items), `:hosts`, `:env`, `:reg`, `:peek`, `:perf`; command bar `:awake 2h` and quick rows run with feedback; existing provider and `perf` states unchanged (perf 600 px, Q7 A).

## One shared keyboard grammar across all 16 prototypes

Implemented once in the shared build layer (`extra.js` / `extra.css`, embedded in every prototype) with small per-tool hooks; no permanent status bars or extra cards were added — the command/filter bar is not in the DOM until pressed and uses F surface tokens (`--ov-bg`, `--ov-border`, `--text`, `--accent`, `--warning`).

- `Ctrl+J` / `Ctrl+K` and `↑`/`↓` move selection in every tool, including while a filter/search input (or the transient filter bar) is focused; on tools without list selection they move focus among the visible controls.
- `j` / `k` move list selection when not typing; inside any text input/textarea/select/contenteditable they type normally and never hijack text input. Typing is verified in Bulk rename filter/regex, editor filter and shared code inputs.
- `/` jumps to Filter/Search: Bulk rename focuses its filter field; the rest open the transient filter bar (or use a dedicated search input); typing filters visible rows (`Esc` clears); the bar is hidden when not in use.
- `Space` toggles (skip/include, on/off, Peek open/close, wrap, selected extension, dock item); native Space still works on focused buttons/checkboxes.
- `Enter` runs the primary action; `Ctrl+Enter` writes/commits (Bulk rename applies, System editors B opens admin write); `Esc` steps back/clears/closes without trapping users.
- `:` in any tool opens the hidden command bar: `:w` apply/write/commit, `:u` undo/restore, `:p` problems, `:a` all, `:r` regex/raw, `:s/pat/repl/` regex (Bulk rename), `:hosts` `:env` `:reg` `:rename` (plus `:peek` `:resize` `:locksmith` `:awake` `:theme` `:display` `:audio` `:pair` `:layout` `:connect` `:extensions` `:backup` `:cli`) jumps; Enter runs · Esc cancels; unknown commands show a hint.

## New and updated states/screenshots

- 16 prototypes, 26 screens, **110 states** (was 105), **162 PNGs** in `design/screens/files-*.png` (110 dark state shots + 26 light + 26 at 200% text). New states: `files-rename-a` `regex` and `command`; `system-editors-b` `command`; `files-peek` `raw`; `files-launcher` `quick`.
- `design/review-files.html` regenerated: 162 images, 434 links, Q1–Q8 picks recorded and applied, new “Dual-audience keyboard grammar” section, updated proof and direction cards. `design/approvals.md` untouched: 26 rows stay `waiting`.

## Keyboard jobs after the grammar change (headless Chrome 159, CDP input, 3 runs each)

- Bulk rename A (chosen) keyboard: `P P ↓ ↓ Space Space Enter Ctrl+Z` — 8 actions / 9 physical keys, 343–378 ms; mouse 6 clicks, 1056–1069 ms. Bulk rename B alternative: 9 actions / 10 keys, 398–418 ms; mouse 7 clicks, 1204–1222 ms.
- System editors B (chosen) keyboard: `↓ Space` (ads off) → `A` → type `10.10.0.5` → `Tab` → type `intranet.contoso.local` → `Enter` (add) → `Ctrl+Enter` (write → admin prompt) → `Enter` (Windows asks) → `Enter` (Yes → result) → `R` (restore) → `Enter` (confirm): 12 actions / 42 physical keys, 1611–1696 ms; mouse 10 clicks + 31 typed keys, 2944–2976 ms. System editors A alternative: 13 actions / 43 keys, 1703–1749 ms; mouse 11 clicks + 31 keys, 3116–3131 ms.

## Checks (scripts in $TMPDIR/opencode/t58, not committed)

- `smoke.mjs`: 188 load combinations (110 states dark + light, high contrast and 200% text per screen) across 16 prototypes → 0 console errors, 0 external requests, 0 unlabelled buttons, exact frames (1,153 buttons inspected).
- `bar.mjs`: 255 review-bar screen/state/theme/scale clicks → 0 failures.
- `interact.mjs`: 85/85 mouse/DOM checks; `keyboard.mjs`: 30/30 keyboard-only checks; `newchecks.mjs`: **111/111** change-pass checks (including 16 regression checks for the fresh-review findings; covers (hidden overlay only until used on all 16 prototypes; Ctrl+J/K and Ctrl+K respond on all 16; `/` opens Filter/Search and Esc clears; typing j/k in inputs stays text; Ctrl+J/K moves selection while the filter bar is focused; Bulk rename filter/regex/CLI/commands; System editors raw diff/filter/CLI/Enter/Ctrl+Enter/jumps; Peek raw view/handoffs/CLI/filter/:h/:q; Shared base32 6×5 150-bit code + commands/j/k/Space; Extensions hash-memory copy/filter/commands; launcher quick rows and :awake 2h; dock j/k/Space/:right; remaining prototype filter/navigation checks; overlay focus/Esc traps, :a clears filters, Extensions Keep off/Deny persist Off, merged PATH label, wrong shared code via body Enter, plain ↑↓ on Extensions/Shared/Dock, locked Enter/show-code Esc/150-bit copy/New-code card/paired selection, filter Enter never firing primary actions, caret preservation, launcher 612 px perf height and Esc-close panel).
- `journey.mjs`: 16 end-to-end runs in each of 3 repeat sets → all passed, 0 console errors; ranges above.
- `huge.mjs`: all 1,340 interactive controls across 110 states at 200% text reachable, 0 zero-size, 0 app/body horizontal overflow.
- `capture.mjs`: 162 PNGs written; `links.mjs`: review page 434 links, 0 missing, 0 external; 162 images, 162 unique, 0 broken; 0 duplicate ids; 0 external resource refs in the 16 prototypes and review page.
- Blood gates unchanged (no product files touched): `blood check --frozen` → `ok: check`; `blood lint` → `ok: 0 lint findings`; `blood test` → `ok listed=0 picked=312 executed=179 passed=312 failed=0 skipped=0 refused=0 cached=133`.

## Fresh-context review (change pass)

One fresh reviewer (subagent, fresh context, same model/variant) confirmed 16 defects; all were fixed and covered with regression checks, screenshots recaptured (162), review page regenerated, and the full suite re-run:
1. Filter overlay lost focus on Ctrl+J/K in tools with no list handler and stayed open after Esc → Ctrl+J/K no longer falls back to focus-move while the overlay is open, and window-level Esc always closes the overlay regardless of focused element.
2. `:a` did not clear active filters on generic prototypes and could re-filter by the letter `a`; Rename A `:a` left its query → shared filter state and command input are separated, `:a` clears `BT_FILTER('')`/generic filter and resets `S.query`; Rename A `setFilterMode('all')`/`:a` clears its query.
3. Extensions Keep off / Esc review / Deny left Pomodoro visibly On → `markPomodoro(false)` persists Off on keep-off, Esc review, Deny and permission back; Allow sets On.
4. Editors B env pane said “PATH editor · User” over merged rows → labelled “PATH editor · merged” with “origin shown per row (User or System)” note.
5. Shared enter-code accepted a wrong code via Enter on unfocused body → all Enter paths call `tryPair()` which compares `S.entered.join('') === CODE_STR`.
6. Plain ↑/↓ selection was dead on Extensions, Shared layout and Dock → ArrowUp/ArrowDown handlers added alongside BT_KEYS.
7. Shared locked screen Enter looked for a non-existent `lock-now` button → now clicks `[data-act="unlock"]`.
8. Shared show-code hinted `Esc Close` but Esc did nothing → `BT_BACK` closes pairing back to paired PCs with “Pairing closed · code discarded”.
9. Shared mismatch copy said “128-bit code” for the 150-bit base32 code → now says “150-bit code”.
10. Shared “New code” only toasted a different code while the card stayed the same → new code toggles to the second predefined base32 code, updates the displayed card, inputs and toast consistently.
11. Shared paired-list j/k selection was invisible → `S.pcSel` state, `.sh-pcrow.sel` styling and click selection make it visible and persistent.
12. Filter-bar Enter also fired the primary action (Peek cloud download, editors B admin, Rename A apply) → Enter in filter mode only applies/closes the filter; Rename A filter Enter blurs/applies the filter without renaming; `Ctrl+Enter` remains the explicit commit.
13. Filter overlay caret jumped to end after each keystroke → caret position is captured on input and restored when the overlay is re-attached after re-render.
14. Launcher perf 600 px panel still clipped the last row by 9 px → perf panel is 612 px (top 16), all six counters and top five programs show without scrolling.
15. Launcher Esc only toasted while leaving the panel open → Esc closes the panel to a small “Panel closed · Alt+Space or Enter opens it again” card with an Open panel button; Enter/Space/Alt+Space reopens.
16. Review page editors B keyboard-path paragraph still described the old 43-key flow → paragraph now distinguishes A (13 actions / 43 keys) from chosen B (12 actions / 42 keys, Ctrl+Enter commits directly; raw full-file diff is `r`/`:r`).

## Status

**approved 2026-12-29** — user’s exact words: “Approval for all”. All 65 rows in `design/approvals.md` (tasks 32, 48, 58) are `approved`; PLAN rows 32, 48 and 58 are `done`; tokens recorded in `plan/spec.md` Chosen design. No Blood UI code was written. Local commit(s) only, nothing pushed, nothing from `plan/` staged.
