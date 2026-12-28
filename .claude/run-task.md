# Task configuration

- Plan and next task: `plan/PLAN.md` (`Next:` line and queue table) — `plan/` is local-only and gitignored, never committed or pushed
- Never select `plan/tasks/MANUAL-*.md`: these files are manual only. Loops, "next task" and subagents skip them; run one only when the user names it in the current chat. The model written in that file applies to it, not the table below.
- UI gate: before any UI code, every screen the task draws must be `approved` in `design/approvals.md`, with the user's own words from the chat. If not: build the HTML prototype, add a `waiting` row, set the task to `needs user approval` in `PLAN.md`, tell the user which file to open, and stop that task. Never approve on the user's behalf; reviewers cannot either.
- Notes: the `## Notes` section of the task file being worked on
- Gates: created by task 01 — `blood check`, `blood lint`, `blood test` locally (macOS, host-independent tests) and the GitHub Actions `ci` workflow on `windows-latest` (check, lint, test, build `BloodToys.exe`, run `--selftest`); until 01 is done there is no project gate
- Focused test: `blood test -k TEXT` or `blood test SYMBOL`
- Constraints: `AGENTS.md`, `plan/spec.md`; the performance budgets in `plan/spec.md#4-performance-budgets` are binding
- High risk: Win32 keyboard hook and input injection (`src/platform/keyboard*`), config write/backup (`src/core/config*`, `src/config*`), autostart registry writes (`src/platform/autostart*`), hotkey registration, release workflow
- Git: local commits allowed after gates pass (stage only task files; no AI attribution); never stage or commit anything under `plan/`; never push until the user asks, except task 01's already-authorized first push to `BunhourLong/bloodtoys`
- Close: set the task's status and `Next:` in `plan/PLAN.md`; write anything that differed from plan into the affected task files; stop after one task

## Worker routing

Project override (user instruction, 2026-12-28). The routing table in `~/.agents/routing.md` does **not** apply to this project: do not dispatch any of its models. Every role uses the same model and variant:

| Job | Provider and model | Options |
| --- | --- | --- |
| Main orchestrator (plan, briefs, diff check, gates, commits) | `opencode` / `opencode-go/deepseek-v4.1-flash` | `variant: max` |
| Task writers (implementation, tests, fixes) | `opencode` / `opencode-go/deepseek-v4.1-flash` | `variant: max` |
| Fresh-context reviewers | `opencode` / `opencode-go/deepseek-v4.1-flash` | `variant: max` |
| Helper / research subagents, and any subagent a task delegates to | `opencode` / `opencode-go/deepseek-v4.1-flash` | `variant: max` |

Every task file and every row in `plan/PLAN.md` names this model. If a task file disagrees with this table, this table wins and the task file is corrected.
