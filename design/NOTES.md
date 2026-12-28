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
