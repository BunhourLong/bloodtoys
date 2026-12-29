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
