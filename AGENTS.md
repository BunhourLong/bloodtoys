# AGENTS.md — `bloodtoys`

Open-source native Windows power tools written in Blood: the complete PowerToys-style suite (Launch, Keys, windows, mouse, screen, clipboard, files, system, sharing; spec A13), shipped as one portable `BloodToys.exe`. Every tool is one registry entry and runs resident or as a short-lived child `BloodToys.exe --tool ID` (spec A14, C1). Performance is the product: every change must respect `plan/spec.md#4-performance-budgets`.

## Stack
- Blood 0.0.25, pinned in `package.blood` (`toolchain: "0.0.25"`); `pkg/ui` + `ui.app` for native UI (Win32 + Direct3D 12 + DirectWrite on Windows); Win32 FFI behind services; first-party Blood packages (`toml`, `fuzzy`, …) where they fit. No .NET, WebView2, Electron or JS runtime.
- Windows x64 only (Windows 10 22H2+ and Windows 11). A `.exe` can only be linked on Windows: GitHub Actions `windows-latest` builds `BloodToys.exe`; this Mac is for code, pure tests, headless UI tests and macOS UI prototypes.

## Commands
- Toolchain on this Mac: `export PATH="$HOME/.blood/bin:$PATH"` (Blood 0.0.25).
- Local gates (macOS): `blood check` · `blood lint` · `blood test` (after adding deps: `blood pkg lock`).
- Focused test: `blood test -k TEXT` or `blood test SYMBOL`.
- Windows build (CI): `blood build bloodtoys.main -o BloodToys.exe` in `.github/workflows/ci.yml` on `windows-latest`.
- Release workflow: `.github/workflows/release.yml` (created by task 19).

## Layout
- `src/main.blood` — entry `bloodtoys.main`; CLI flags (`--version`, `--selftest`, `--bench`) and app bootstrap.
- `src/core/` — pure, platform-free logic: keys/remap model, query parsing, ranking, calculator, config model, tool registry/lifecycle (`src/core/tools/`), string table (`src/core/strings/en.blood`).
- `src/platform/` — platform service interfaces, Win32 FFI layers, fakes; tool process/pipe/restore/toast services (`tool_process*.blood`, `pipe*.blood`, `restore_journal*.blood`, `toast.blood`).
- `src/app/` — startup/flags, launcher resident tool (`launcher_tool.blood`), tool host runtime (`tool_host.blood`), tool CLI and child entry (`tool_cli.blood`, `child_tool.blood`), panel app.
- `src/tools/ID/` (glue), `src/core/ID/` (pure logic) and `src/platform/ID*` (Win32) per tool task (C1). Launcher providers live in `src/core/launch/`.
- `src/ui/` — `pkg/ui` screens: launcher panel, settings, tray.
- `assets/` — `icon.ico` and static assets. `.github/workflows/` — CI and release. `docs/` — performance record, QA checklist, `docs/interop.md`. `design/` — approved prototypes and approvals.
- `plan/` — `spec.md`, `PLAN.md`, `tasks/` — local-only and gitignored; never stage, commit or push it.

## Model
- Every role and every subagent uses `opencode-go/deepseek-v4.1-flash` with variant `max` (`.claude/run-task.md` overrides the global routing table). Each task file names its model.

## Constraints
- Follow `plan/spec.md`: decisions, performance budgets, safety rules, assumptions. Never loosen a hard budget without a recorded measurement and reason in `spec.md`.
- Never block the UI thread on disk, network, process spawns or indexing; no periodic timers while hidden; no blank frame on hotkey show.
- TDD: tests first for behaviour; headless UI tests (`ui.FakeShell` / `Window.headless`) for UI logic; a real check through the normal entry point.
- Win32 hooks/injection: never react to our own injected input; the hook callback decides only by a bounded lookup in an immutable table and calls nothing but `CallNextHookEx` (spec A15), all effects are queued to a worker; pass through when unsure.
- Config writes are atomic with a last-good backup; never lose the user's `config.toml`. Tool settings live in `[tools.ID]`; disabled means zero hooks, hotkeys, threads, windows, timers or verbs (C2).
- Tool commands appear in the launcher and as `BloodToys tool ID COMMAND [--json]` (exit 0 ok, 1 failed, 2 usage, 3 tool off); child request data goes over a private pipe, never a shared temp file.
- No telemetry; no network calls except explicit user actions (web search or URI opens); no secrets in the repo.
- Do not edit `plan/PLAN.md` outside closing your own task.

## Read when
- `plan/spec.md` — scope, architecture, performance budgets, risks, assumptions, sources.
- `plan/PLAN.md` — task queue, dependencies, status.
- `plan/tasks/` — the current task file (Goal, Expected result, Owned files, Done when, Notes).
- `docs/performance.md` — measured baseline and benchmark commands (after task 03).
