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

# Window, mouse and keyboard tools — task 32 (waiting for user approval)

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

Sample data only; no screen reader or real Windows tested. The list of Windows-owned chords (`Tab`, `F4`, `S`, `D`) is a hand-written sample — tasks 16/25/45 must verify it against Microsoft documentation and Windows APIs before using it in code. F theme tokens and the approved shared overlay token values are reused unchanged (`--ov-border`, `--ov-plate`, `--ov-scrim`, `--ov-bg`; label colours alias the approved plate/text). Preview-only mock-scene variables local to these prototypes — `--desk-1`, `--desk-2`, `--desk-3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border` — are listed here for approval and are not production F tokens. **Status: waiting for user approval.** Task 32 is `needs user approval` in `PLAN.md`; 24 rows are `waiting` in `design/approvals.md`; the user gets `design/review-windows.html`. No Blood UI code was written.

---

# Screen and clipboard tools — task 48 (waiting for user approval)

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

Sample data only; no screen reader or real Windows tested. Tool pages use the 960 × 660 F frame; overlay scenes use 1040-wide desktop context. F theme tokens (`--app-bg`, `--panel`, `--accent`, …) and the approved shared overlay token values (`--ov-bg`, `--ov-border`, `--ov-plate`, `--ov-label-*`, `--ov-scrim`, `--ov-toast-bg`, `--ov-accent*`, `--ov-warn*`) are reused unchanged; the preview-only mock-scene variables from task 32 (`--desk-1/2/3`, `--desk-glow`, `--win-bg`, `--win-bar`, `--win-border`) are reused as-is. **Status: waiting for user approval.** Task 48 is `needs user approval` in `PLAN.md`; 15 rows are `waiting` in `design/approvals.md`; the user gets `design/review-screen.html`. No Blood UI code was written.
