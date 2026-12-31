# Performance

Performance is a number the project can fail, not an opinion. `BloodToys.exe --bench` measures the
budget rows of `plan/spec.md#4-performance-budgets` that are measurable now, prints PASS/FAIL
against the hard gates, and writes a report. The first baseline and the pending Windows rows are
below; the task 06–12 local measurements stay in their sections after the task 03 material.

## How to run (task 03)

```sh
# Full gate on a real Windows 10/11 x64 desktop (free Alt+Space first):
BloodToys.exe --bench --gate --report perf.txt

# Machine-readable output: a JSON array with one object per metric
# (id, name, unit, samples, p50, p95, p99, value, target, gate, status, placeholder, source,
# reason, detail). Stdout is valid JSON; the report file gets the same text.
BloodToys.exe --bench --json --report perf.json
BloodToys.exe --bench --gate --quick --report perf-quick.txt

# CI runner (no real GPU): software/WARP path, real-hardware rows listed as skipped (ci).
BloodToys.exe --bench --no-gpu --report bench-ci.txt
```

- Flags combine: `--bench`, `--gate`, `--no-gpu`, `--quick`, `--json`, `--report FILE`.
- `--report FILE` writes the report there; without it the report is written to the harness's own
  temp directory (`%TEMP%\bloodtoys-bench-<tag>\report.txt` or `.json`) and the path is printed to
  stderr. Reports never go into `%APPDATA%\BloodToys`, `%LOCALAPPDATA%\BloodToys` or the user's
  config/history/log folders. Probe and burst temp files are removed after use.
- `--quick` scales the run: P1/P2 20 cycles, P4 10 rounds (80 samples), P11 100 cycles, hidden
  settle/measure 1 s/5 s, visible settle/measure 1 s/2 s. P5/P6 keep 5 fresh probe starts because
  p50 of 5 starts is the metric definition.
- `--no-gpu` sets `BLOOD_UI_PREFER_WARP=1` before any panel window opens and lets the suite run
  on software rendering. On a non-CI machine where the panel cannot open (with or without
  `--no-gpu`), the run exits 2 (environment cannot run the requested suite) instead of letting
  skipped rows pass a gate. On CI, the rows that only make sense on real hardware
  (P1/P2/P3/P10/P11) are reported as `skipped (ci)` with the reason.
- On Windows the bench points `BLOODTOYS_CONFIG_DIR`, `BLOODTOYS_HISTORY_FILE` and
  `BLOODTOYS_LOG_FILE` at its own temp directory and forces `BLOODTOYS_TRACE=0` before opening
  any panel window, so bench/probe runs never read or write the real config, history or log
  folders; probes inherit the same overrides.
- Exit codes: `--bench --gate` returns 0 when every non-placeholder hard gate passes, 1 when any
  hard gate fails (failing IDs are printed), 2 when the environment cannot run the requested suite
  (e.g. no GPU without `--no-gpu`, or the report file cannot be written). Without `--gate`, a
  completed run returns 0; suite/environment errors return 2.
- On non-Windows hosts `--bench` runs only the pure in-process P4 benchmark (5,000-entry
  scoring/filter/ranking) and lists every Windows-only row as `skipped (not windows)`; P13 is
  always `skipped (manual)`.
- P3 is checked from the live presented scene of every P1 cycle (query input focus id, the three
  default row titles and their presented rects), not from a hardcoded flag.
- P9–P11 (and the CI desktop probe) read `PROCESS_MEMORY_COUNTERS_EX.PrivateUsage` per task 03's
  Windows counter list; the P13 recipe below uses the OS `WorkingSetPrivate` counter for both
  apps, so record `PrivateUsage` from `GetProcessMemoryInfo` too when comparing P13 if the two
  numbers need to line up exactly.
- Placeholder rows: P6 is marked `placeholder: true` and excluded from the gate until task 08
  installs the real apps index (the harness currently builds the 5,000-entry fixture as the index
  readiness stand-in). P4 already uses the real task 06 pipeline (`launch_fixture_candidates(5000)`
  → `prepared_batch_new` once → `prepared_batch_query` per synthetic keystroke), so it is not a
  placeholder.
- Internal helper invocations (spawned by the harness, not user flags): `--bench-probe FILE`,
  `--bench-burn`, `--bench-disk DIR N`, `--bench-spawn`.

## Budgets and hard gates

Source: `plan/spec.md#4-performance-budgets` (P1–P13, rules R1–R10). MiB ("MB") is 1,048,576 bytes.
A hard gate is a failing gate; no gate is edited in this file.

| ID | Metric | Target | Hard gate |
|---|---|---|---|
| P1 | Hotkey → panel visible, warm, p50 / p95 | ≤ 16 ms / ≤ 33 ms | p95 ≤ 50 ms |
| P2 | Hotkey → panel visible during login/startup burst, p95 | ≤ 50 ms | ≤ 100 ms |
| P3 | First frame after show is usable (input focused, default rows painted) | always | any violation |
| P4 | Keystroke → updated results, 5,000 indexed apps, p95 / p99 | ≤ 8 ms / ≤ 16 ms | p99 ≤ 33 ms |
| P5 | Cold process start → panel fully warmed (hidden panel rendered, hotkey registered) | ≤ 200 ms | ≤ 400 ms |
| P6 | Process start → 5,000-app index fully ready | ≤ 1 s | ≤ 3 s |
| P7 | Hidden idle, 60 s: CPU time consumed | 0 ms | > 50 ms (i.e. gate passes at ≤ 50 ms) |
| P8 | Hidden idle, 60 s: disk bytes written / heap growth | 0 B / 0 B | any periodic write or growth |
| P9 | Hidden idle: private working set after trim-on-hide | ≤ 20 MB | ≤ 35 MB |
| P10 | Visible panel, idle: private working set (10 s average) | ≤ 45 MB | ≤ 75 MB |
| P11 | 1,000 × (show → type 8 chars → hide): private working set growth | ≤ 2 MB | ≤ 5 MB |
| P12 | `BloodToys.exe` size on disk | ≤ 8 MB | ≤ 15 MB |
| P13 | Against PowerToys Run on the same machine (hotkey→visible p50, hidden idle private working set) | ≥ 5× faster; ≤ ¼ RAM | must beat PowerToys Run on both; record both |

## Reference-machine record block

Fill and keep with every baseline table:

```text
Date:
Machine / model:
CPU:
RAM:
GPU / display driver:
Windows build (winver / Get-ComputerInfo OsVersion):
Power plan:
BloodToys commit / exe size:
Blood toolchain: 0.0.25
PowerToys version (for P13):
Notes (running apps, antivirus, network):
```

Local macOS host used for the non-Windows P4 check below (not a Windows baseline):

```text
Date: 2026-12-29
Machine / model: Apple Mac (arm64)
CPU: Apple M5
RAM: 16 GB
GPU: Apple M5 integrated
OS: macOS 26.6.2 (arm64)
Blood toolchain: 0.0.25
```

## First baseline (task 03, 2026-12-29)

No public push or Windows desktop was available in the agent environment; the Windows rows are
pending the exact commands in the next section. This table is filled in once the Windows run
happens and is kept per ID with its source (real hardware, CI runner, or pending).

| ID | Baseline value | Target | Hard gate | Status | Source |
|---|---|---|---|---|---|
| P1 | pending | ≤ 16 ms / ≤ 33 ms | p95 ≤ 50 ms | pending (Windows) | real hardware needed |
| P2 | pending | ≤ 50 ms | ≤ 100 ms | pending (Windows) | real hardware needed |
| P3 | pending | always | 0 violations | pending (Windows) | real hardware needed |
| P4 | p50 0.231 ms / p95 0.409 ms / p99 0.564 ms (800 samples, 8-key sequence) | ≤ 8 ms / ≤ 16 ms | p99 ≤ 33 ms | **PASS** | local macOS host, real 5,000-entry pipeline |
| P5 | pending | ≤ 200 ms | ≤ 400 ms | pending (Windows) | real hardware / CI probe |
| P6 | pending (placeholder index until task 08) | ≤ 1 s | ≤ 3 s | pending (Windows) | real hardware / CI probe |
| P7 | pending | 0 ms | ≤ 50 ms | pending (Windows) | real hardware / CI |
| P8 | pending | 0 B / 0 B | no periodic write/growth | pending (Windows) | real hardware / CI |
| P9 | pending | ≤ 20 MB | ≤ 35 MB | pending (Windows) | real hardware / CI |
| P10 | pending | ≤ 45 MB | ≤ 75 MB | pending (Windows) | real hardware needed |
| P11 | pending | ≤ 2 MB | ≤ 5 MB | pending (Windows) | real hardware needed |
| P12 | pending | ≤ 8 MB | ≤ 15 MB | pending (Windows) | CI / real hardware |
| P13 | pending (not measured) | ≥ 5× faster; ≤ ¼ RAM | beat both | pending (manual) | real hardware needed |

Local host commands and evidence (macOS, Apple M5, 16 GB, macOS 26.6.2, Blood 0.0.25):

```sh
blood build bloodtoys.main -o /tmp/bloodtoys
/tmp/bloodtoys --bench --gate --report /tmp/perf-macos.txt
# exit 0; clean table; P4 p50=0.231 p95=0.409 p99=0.564 ms PASS; P1-P3,P5-P13 skipped
/tmp/bloodtoys --bench --quick --json --report /tmp/perf-macos.json
# exit 0; valid JSON array of 13 metric objects; P4 source=local-host
blood bench -k perf
# bloodtoys.bench_perf_p4_keystrokes: median 2,114,042 ns/iter, p95 2,967,542 ns/iter,
# 8.2 MiB peak RSS; 1 benchmark (-O3), each iter = 8 synthetic keystrokes
```

The previous task 06 `blood bench -k launch` also covers the 5,000-entry pure scoring/filter path
(medians 191–248 µs/query, recorded in the Launcher core section below).

### Pending Windows baseline — exact commands

1. Real Windows 10/11 x64 desktop (close PowerToys Run or any other owner of Alt+Space first):
   `BloodToys.exe --bench --gate --report perf.txt`
   Copy the printed table, exit code, and reference-machine block into the table above; if a hard
   gate misses, leave the gate unchanged, record the measured value, suspected cause and follow-up
   owner below.
2. Push approval → Windows CI: `.github/workflows/ci.yml` runs `BloodToys.exe --bench --no-gpu
   --report bench-ci.txt` (informational, failure does not fail CI until task 18) and the desktop
   probe; download artifact `bloodtoys-ci-informational` (`bench-ci.txt`, `probe.json`,
   `probe-*.png`) and record which rows were `skipped (ci)`.
3. Desktop probe locally on Windows: `pwsh -File src/perf/ci-desktop-probe.ps1 -Exe .\BloodToys.exe
   -OutDir . -HiddenSeconds 60` (writes the same `probe.json` and screenshots; informational, never
   replaces the manual desktop check).
4. P13: run the PowerToys Run comparison procedure below on the same machine and fill the P13 row.

## PowerToys Run comparison procedure (P13)

Run on the same Windows machine, same power plan, same display scaling and same background apps;
measure one tool at a time with the same activation shortcut (free Alt+Space, or change our hotkey
in a future config task and record it).

1. **Record the machine** in the reference block, including `PowerToys` version.
2. **Hotkey → visible at 60 fps:** start a 60 fps screen recording (Xbox Game Bar `Win+G` or OBS,
   60 fps, constant frame rate). With the app hidden, press Alt+Space 10–15 times with a clear
   pause between presses; include a visible keystroke echo or external stopwatch if available.
   Step frame-by-frame from the frame the key is pressed to the frame the panel is fully visible;
   convert frames to ms (`frames / 60 × 1000`). Use the same procedure for `PowerLauncher.exe`
   (PowerToys Run/Command Palette) and `BloodToys.exe`. Report p50 number of trials and the
   BloodToys/PowerToys ratio (target ≥ 5× faster; P13 must beat PowerToys Run).
3. **Hidden idle private working set after 60 s:** start each app hidden (panel closed), wait 60 s
   without interacting, then run in PowerShell (twice, 5 s apart, to confirm the process is idle):

   ```powershell
   Get-CimInstance Win32_PerfRawData_PerfProc_Process |
     Where-Object { $_.Name -in @('PowerLauncher', 'BloodToys') } |
     Select-Object Name, IDProcess, WorkingSetPrivate, IOReadBytesSec, IOWriteBytesSec |
     Format-Table -AutoSize
   ```

   Record `WorkingSetPrivate` for both (`WorkingSetPrivate` is the private working set in bytes;
   convert to MB with 1 MiB = 1,048,576 B). Target ≤ ¼ of PowerToys Run's value; P13 requires
   BloodToys to be smaller on this metric too. Record both raw values and the ratio in the table
   above.

## CI desktop probe (informational)

`src/perf/ci-desktop-probe.ps1` runs on the Windows CI job after the build:

- It checks for an interactive desktop (`UserInteractive`, `OpenInputDesktop`, screen metrics and
  a test capture). If the runner has no usable desktop it writes `probe.json` with
  `skipped: true`, prints `skipped (no desktop): <reason>` and passes.
- With a desktop it starts `BloodToys.exe` hidden, sends Alt+Space with `SendInput`, captures
  `probe-shown.png`, types `abc` with `SendInput` Unicode keystrokes, captures `probe-typed.png`,
  sends Esc, captures `probe-hidden.png`, leaves the process hidden for 60 s, and records CPU ms,
  private working set MB, handles and GDI objects in `probe.json`. It kills the process in
  `finally`. The pictures and `probe.json` upload as artifact `bloodtoys-ci-informational`.
- It is informational and never replaces the manual real-desktop check or the real-hardware
  `--bench --gate` baseline.

## Input hooks (task 25)

| ID | Metric | Target | Hard gate | Measured |
|---|---|---|---|---|
| S1 | Hook callback time, p99 / max | ≤ 50 µs / ≤ 0.5 ms | max ≤ 5 ms | not measured (needs Windows) |

Measure on a real desktop: `BloodToys.exe --input-soak 300 --report soak.txt`, then run
`src/perf/input-soak.ps1` in another PowerShell window. `callback p99 us` and `callback max us`
in `soak.txt` are the S1 numbers, and `longest delivery us` is the longest wait from callback to
the input loop for the swallowed Pause key. The clock is read only in this diagnostic. The table
and hook state (about 6 KB together) are copied on every event, so S1 has to prove that cost.

## Gaps and follow-ups

| Gap / miss | Owner | How it closes |
|---|---|---|
| Windows real-hardware baseline table rows (P1–P3, P5–P13) are pending; no push approval / Windows PC in the agent environment | user + task 03 close | Push `main`, run `BloodToys.exe --bench --gate --report perf.txt`, fill the baseline table and Notes; verify CI artifacts |
| P6 uses a placeholder fixture index (`placeholder: true`, excluded from gate) | task 08 (apps provider) | Replace the probe's fixture build with the real 5,000-app index loader; remove `placeholder: true` |
| P7/P8 hidden idle wake source: `pkg/ui` 0.0.25 caps Windows poll waits at 2 s (A5a), ~30 wakes/min with no work | task 18 (if measured P7 > 50 ms or P8 write/growth) | Fix the wait source (longer blocking wait or upstream `pkg/ui` fix) before considering any budget change; never edit the gate |
| P9 trim-on-hide: the harness calls `EmptyWorkingSet` as the R3 trim-on-hide stand-in; product trim wiring is later | task 13 / task 18 | Wire trim-on-hide into the real hide path (R3); then the same P9 measurement reflects the product |
| P10/P11 memory depends on `pkg/ui` + GPU/DirectWrite footprint | task 13 / task 18 | Measure on real Windows; reduce per-show allocations/caches in task 18 if over gate |
| P12 exe size depends on link/runtime growth | task 18 / task 19 | Measure on CI artifact; trim unused code/runtime if over gate |
| P13 PowerToys Run comparison not measured | user (manual) | Run the recipe above on the same machine and fill P13 |
| CI desktop session availability unknown (hosted runner may have no desktop) | CI run after push | First Windows run reports `skipped (no desktop)` or probe numbers; record result |
| Real-hardware rows P1/P2/P3/P10/P11 skipped on CI | by design (task 03 / task 18) | Only real Windows hardware fills those; CI keeps informational rows |


## Launcher core (task 06)

The launcher query pipeline is pure Blood under `src/core/launch/`: prefix parse → candidate
collection from enabled providers → one normalization pass per candidate batch → fuzzy score and
filter → bounded top-N ranking (`match_score + provider_weight + frecency_boost`, deterministic
tie-breaks) → `max_results` (default 8). Frecency uses an injected `now_unix`; there is no hidden
wall clock and no Win32, UI or process dependency in the core.

Fixture: `launch_fixture_candidates(5000)` in `src/core/launch/fixture.blood` builds 5,000
deterministic app candidates (18 recognizable apps plus generated names, unique ids, executable
aliases) and is normalized once into a `PreparedBatch` before timing starts (setup is untimed).
Each timed query shape is `f`, `fi`, `fire`, `firef`, `zzzz`.

### How to run

```sh
# Blood's statistical benchmark: five query shapes, median (p50) and p95, plus allocation stats.
blood bench -k launch
blood bench -k launch --json

# p50/p95/p99 per query shape with the P4 gate verdict (what the stock bench table does not print).
blood run --release bloodtoys.launchbench.main -- --iterations 2000
```

`blood bench`'s stock table prints only median (p50) and p95; its JSON adds allocation counts but
no p99. The companion runner times one full `prepared_batch_query` call per sample (parse →
score/filter 5,000 entries → sort → top 8) and prints nearest-rank p50/p95/p99 plus the P4 gate
verdict. The development build (`blood run` without `--release`) is recorded below too so a
debug build cannot hide a regression.

### Measured numbers (2026-12-28)

Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25. `blood bench` builds `-O3`.

`blood run --release bloodtoys.launchbench.main -- --iterations 2000` (ms per query):

| Query | p50 | p95 | p99 | P4 gate (p99 ≤ 33 ms) |
|---|---|---|---|---|
| `f` | 0.191 | 0.226 | 0.266 | PASS |
| `fi` | 0.219 | 0.239 | 0.252 | PASS |
| `fire` | 0.242 | 0.259 | 0.275 | PASS |
| `firef` | 0.240 | 0.248 | 0.259 | PASS |
| `zzzz` | 0.231 | 0.388 | 0.501 | PASS |

`blood run bloodtoys.launchbench.main -- --iterations 2000` (development build, ms per query):

| Query | p50 | p95 | p99 | P4 gate (p99 ≤ 33 ms) |
|---|---|---|---|---|
| `f` | 1.268 | 2.460 | 3.388 | PASS |
| `fi` | 1.372 | 1.566 | 3.017 | PASS |
| `fire` | 1.388 | 2.146 | 3.298 | PASS |
| `firef` | 1.356 | 1.393 | 1.418 | PASS |
| `zzzz` | 1.295 | 1.332 | 1.351 | PASS |

`blood bench -k launch` (`-O3`; median / p95 in µs; allocs and heap bytes per query from `--json`):

| Benchmark | median | p95 | allocs/query | heap bytes/query |
|---|---|---|---|---|
| `bench_launch_query_f` | 206.7 µs | 260.9 µs | 18 | 2,832 B |
| `bench_launch_query_fi` | 222.4 µs | 229.7 µs | 18 | 2,832 B |
| `bench_launch_query_fire` | 224.6 µs | 229.7 µs | 18 | 2,832 B |
| `bench_launch_query_firef` | 225.8 µs | 230.7 µs | 10 | 1,520 B |
| `bench_launch_query_zzzz` | 214.5 µs | 221.3 µs | 1 | 200 B |

(Timings move by ~10–20% between runs on a shared machine, and shared-host noise can spike a few
samples; even the noisiest development p99 is under 4 ms against the 33 ms gate.)

### Budget check

- **P4** — keystroke → updated results, 5,000 indexed apps: target p95 ≤ 8 ms / p99 ≤ 16 ms; hard
  gate p99 ≤ 33 ms. Worst measured p99 is **0.501 ms** (release) and **3.388 ms** (development),
  against the 33 ms gate. → PASS with >60× headroom in release and >9× in a development build.
- **R5** — the scoring kernel over a pre-normalized title is allocation-free, proven by
  `@budget(max_heap_allocs: 0)` in `src/core/launch/score_tests.blood`. The ranking pass reuses no
  per-match buffer: bounded top-N insertion allocates only `max_results` slots (≤ 8), and a query
  allocates only the returned top-8 candidates: 1–18 allocations, ≤ 2.8 KB per query. Replacing a
  sort-all buffer (5,000 entries = ~120 KB/query) with top-N insertion cut heap bytes per query by
  ~40–600×.
- **R6** — normalized lowercase titles/aliases and `provider:id` keys are precomputed once per
  candidate batch; the scoring loop is one-pass fuzzy scoring with no regex.
- **R8** — numbers recorded here and in `plan/tasks/06-launcher-core.md` Notes.

### Pending / Windows

Task 03's `src/perf` harness now calls this real pipeline (`launch_fixture_candidates(5000)` →
`prepared_batch_new(...)` once, then `prepared_batch_query` per synthetic keystroke) as its P4
row; the fixture and pipeline are package-private in `namespace bloodtoys`, like the rest of this
pure core. The local macOS P4 number is in the task 03 baseline table above; the Windows
`--bench --gate` run is pending push approval and a real Windows desktop (exact commands in
task 03's section).

## Calculator provider (task 07)

The safe calculator lives in `src/core/launch/calc.blood` (evaluator and result formatter) and
`src/core/launch/calculator.blood` (`CalculatorProvider` implementing the task 06 `Provider`
contract). It is pure Blood with no host, UI or clock access, and works both as the `=` direct
provider and in global queries for natural math input (`2+2`, `sqrt(16)`, `50%`, `2^10`).

- **Evaluation:** one recursive-descent pass over the input bytes. Bounded to 256 bytes of trimmed
  input and 64 levels of nesting (parentheses, function calls, unary chains, right-associative
  powers); rejects division by zero, non-finite intermediates/results (overflow, NaN domains,
  `171!`, exponents beyond ±308) and malformed input. No `eval`, no traps.
- **Allocation:** `calc_eval` allocates nothing; `@budget(max_heap_allocs: 0)` in
  `src/core/launch/calc_tests.blood` proves it over valid, invalid, deep, long and Unicode inputs.
  A global keystroke that is not math (`firefox`) allocates nothing in `CalculatorProvider.search`.
  Only a valid result builds the one row candidate: 7 allocations, 1,432 bytes.
- **Formatting:** up to 10 fractional digits within 15 significant digits, comma grouping, trailing
  zeros stripped, no negative zero; scientific notation (`1.5e+15`) at or above 1e15. Matches the
  approved prototype row (`42 * 1337` → title `56,154`, subtitle `42 × 1337`, action `Copy`).

### How to run

```sh
blood bench -k calc
blood bench -k calc --json
```

### Measured numbers (2026-12-28)

Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25. `blood bench` builds `-O3`.
Allocation counts and heap bytes are from `blood bench -k calc --json`.

| Benchmark | median | p95 | allocs/iter | heap bytes/iter |
|---|---|---|---|---|
| `bench_calc_eval_simple` (`42 * 1337`) | 16.7 ns | 17.9 ns | 0 | 0 B |
| `bench_calc_eval_complex` (`sqrt(16) + 2^10 * (3.5 - 1.25)`) | 92.1 ns | 115.6 ns | 0 | 0 B |
| `bench_calc_provider_search` (full row build, `42 * 1337`) | 98.6 ns | 102.1 ns | 7 | 1,432 B |
| `bench_calc_global_miss` (`firefox` in `CalculatorProvider.search`) | 11.4 ns | 12.5 ns | 0 | 0 B |
| `bench_calc_hostile_nesting` (120 `(` rejected at depth 64) | 970.0 ns | 1,026.1 ns | 0 | 0 B |

Run-to-run noise on the shared machine is ~10–20%.

### Budget check

- **R5** — the evaluator kernel is allocation-free, proven by `@budget(max_heap_allocs: 0)`
  (`calc_budget_probe`). A calculator miss on an ordinary keystroke allocates nothing; the hit row
  is 7 allocations / 1,432 B.
- **R8** — numbers recorded here and in `plan/tasks/07-calculator-provider.md` Notes.
- **P4 (no regression)** — `blood bench -k launch` after task 07: medians 212.3–240.6 µs, p95
  218.9–346.5 µs across two runs (task 06: 206.7–225.8 µs median, 221.3–313.4 µs p95 — same code
  path, shared-machine noise; the `f` p95 spike is the noisy outlier). `blood run --release
  bloodtoys.launchbench.main -- --iterations 2000`: p99 0.221–0.251 ms across `f`, `fi`, `fire`,
  `firef`, `zzzz`, all PASS against P4's 33 ms p99 gate. The calculator's ~12 ns miss cost per
  global keystroke is negligible beside the 0.25 ms app batch.

## Quick commands providers (task 10)

The four quick-command providers live in `src/core/launch/{web,uri,shell,commands}.blood` and
implement task 06's `Provider` contract. They are pure Blood with no Win32, process, network or
clock access, and each result row carries a typed `ActionTarget` (`Url`, `Shell` or `System`) that
the UI/platform layer executes only on an explicit Enter:

- **Web (`??`)** — direct-only; builds one default-browser search row with an RFC 3986
  percent-encoded query (`https://www.google.com/search?q=…`, space `%20`).
- **URI (`//`)** — direct-only; normalizes bare addresses to `https://`, lowercases an allowlisted
  scheme (`http`, `https`, `mailto`, `ftp`, `file`, `ms-settings`), treats `host:port` as bare,
  and rejects unsafe schemes (`javascript:`, `data:`, `cmd:`, …), whitespace/control bytes, `"` and `\`.
- **Shell (`>`)** — direct-only; shows exactly the trimmed command and puts the identical string in
  `.Shell { command }`; never executes anything and never answers a global query.
- **System commands (`$` + global keywords)** — 21-row catalog: lock, sleep, restart, shut down,
  sign out, recycle bin, plus 15 Settings/Windows Security pages. Direct `$` filters with 1+ chars;
  global keyword matching requires 3+ ASCII chars and a title/alias/word prefix, so ordinary
  keystrokes add no command noise. Weight 50 ranks keyword matches below exact app matches.
- **Allocation:** commands global miss (21 rows scanned, no match), short query, rejected URI,
  empty shell/web or non-direct input all allocate nothing, proven by
  `@budget(max_heap_allocs: 0) quick_budget_probe` in `src/core/launch/commands_tests.blood`.
  Row building allocates only on a hit (3–9 allocations for one candidate).

### How to run

```sh
blood bench -k quick
blood bench -k quick --json
```

### Measured numbers (2026-12-29)

Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25. `blood bench` builds `-O3`.
Allocation counts and heap bytes are from `blood bench -k quick --json`.

| Benchmark | median | p95 | allocs/iter | heap bytes/iter |
|---|---|---|---|---|
| `bench_quick_web_search` (full row, `weather in Da Nang`) | 106.6 ns | 115.4 ns | 9 | 1,856 B |
| `bench_quick_uri_normalize` (`example.com/path?q=1`) | 21.6 ns | 24.8 ns | 1 | 64 B |
| `bench_quick_uri_search` (full row) | 61.4 ns | 65.2 ns | 6 | 1,592 B |
| `bench_quick_shell_search` (full row, `ipconfig /all`) | 25.9 ns | 28.0 ns | 3 | 1,328 B |
| `bench_quick_commands_global_miss` (`firefox` in `CommandsProvider.search`) | 747.4 ns | 787.1 ns | 0 | 0 B |
| `bench_quick_commands_global_hit` (`lock`) | 805.5 ns | 820.7 ns | 4 | 1,432 B |
| `bench_quick_commands_global_wide` (`settings`, 15 rows) | 985.2 ns | 1,026.5 ns | 48 | 15,432 B |
| `bench_quick_commands_direct_all` (`$`, all 21 rows) | 1,106.3 ns | 1,389.9 ns | 67 | 25,520 B |

Run-to-run noise on the shared machine is ~10–20% (the same table measured 996–1,112 ns for the
commands benchmarks before the token-boundary fix). The ~0.75–1.0 µs commands global miss is 21
title/alias/token scans with zero allocation — about 0.3–0.4% of the 0.22 ms 5,000-app query batch
below, so it does not move the P4 budget.

### Budget check

- **R5** — `quick_budget_probe` (`@budget(max_heap_allocs: 0)`) covers command global miss
  (`firefox`), short global query (`lo`), command direct miss (`zzzz`), non-ASCII query, rejected
  web/uri/shell fast paths and global URI input. All pass with 0 allocations.
- **R8** — numbers recorded here and in `plan/tasks/10-quick-commands.md` Notes.
- **P4 (no regression)** — `blood bench -k launch` after task 10: medians 217.7–232.3 µs, p95
  220.7–326.9 µs (task 07: 212.3–240.6 µs median, 218.9–346.5 µs p95 — same query path,
  shared-machine noise; the `f` p95 spike is the noisy outlier). `blood run --release
  bloodtoys.launchbench.main -- --iterations 2000`: p99 0.240–0.272 ms across `f`, `fi`, `fire`,
  `firef`, `zzzz`, all PASS against P4's 33 ms p99 gate. `CommandsProvider` adds ≤ ~1.1 µs and
  0 allocations to a global miss.

## History and frecency (task 12)

Bounded launch history and ranking frecency live in `src/core/launch/history.blood` with the
pure file codec in `history_codec.blood`; `src/platform/history_file.blood` owns path selection
(`%LOCALAPPDATA%\BloodToys\history` on Windows, `BLOODTOYS_HISTORY_FILE` override) and atomic file
IO. Each `HistoryEntry` stores the original candidate snapshot keyed by `provider:id`
(`uses`, `last_used_unix`, title/subtitle/category/icon/aliases/default action) and is the single
source of truth for both `!!` rows and `Context.frecency` (`history_state_frecency`). Shell
commands and calculator results are never recorded; shell targets have no file encoding. At most
256 entries are kept (least-recently-used eviction: oldest `last_used_unix`, then fewest `uses`,
then key ascending). `HistoryProvider` keeps origin provider/id/actions so `!!` rows re-run the
original action and re-launching one increments the same frecency entry; it normalizes entries once
into a task 06 `PreparedBatch` at construction and uses `rank_prepared` for defaults/search, so
the `!!` hot path gets the allocation-free scoring kernel and bounded top-N ranking.

The file is a versioned line-oriented percent-encoded text format (`v1`, 14 tab-separated fields);
malformed lines are skipped individually, input is bounded to 24 KiB per line and 8 MiB per file,
duplicate keys keep the last valid line, and output is canonical (sorted by frecency key). Saves
use `std.sys.Fs.write_atomic` after creating parent directories; reads use
`read_regular_bounded`. No IO runs on the show or keystroke path: task 13 loads at startup and
saves on a worker after a launch/clear event (R1/R2/R5).

### How to run

```sh
blood bench -k history
blood bench -k history --json
```

### Measured numbers (2026-12-29)

Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25. `blood bench` builds `-O3`.
Six benchmarks run against a 64-entry state built before the timed loop; allocation counts and
heap bytes are from `blood bench -k history --json`.

| Benchmark | median | p95 | allocs/iter | heap bytes/iter |
|---|---|---|---|---|
| `bench_history_defaults` (empty-view rows, 64 entries) | 960.7 ns | 1,229.6 ns | 18 | 3,088 B |
| `bench_history_search_hit` (`!! fire` on 64 entries) | 6.63 µs | 7.03 µs | 4 | 568 B |
| `bench_history_search_miss` (`!! zzzz` on 64 entries) | 5.76 µs | 5.98 µs | 1 | 200 B |
| `bench_history_record_use` (existing entry update) | 48.9 ns | 52.2 ns | 1 | 200 B |
| `bench_history_serialize` (64 entries) | 33.1 µs | 34.0 µs | 1,921 | 152,200 B |
| `bench_history_parse` (64-entry canonical text) | 25.4 µs | 26.1 µs | 1,366 | 193,856 B |

Run-to-run noise on the shared machine is ~10–20%. Serialize/parse are persistence paths (worker
thread, not on show/keystroke); the first version of `HistoryProvider` normalized every entry on
each `!!` search/defaults call (33 allocs / 15.5 KB per search miss, 161 allocs / 49.7 KB per
64-entry defaults); switching to a pre-normalized `PreparedBatch` + `rank_prepared` cut that to
0–1 allocs / ≤ 200 B on a miss and 18 allocs / 3 KB for defaults, and 2.5–3× faster.

### Budget check

- **R1/R2** — pure core has no IO/clock; file read/save are explicit platform calls (task 13 calls
  them at startup / after launch on a worker); no timers or periodic writes in this task.
- **R5** — `!!` search miss is 1 allocation (200 B) and defaults returns only top-N rows
  (18 allocs / 3 KB for 8 rows); the scoring kernel remains task 06's zero-allocation probe.
  `history_state_record_use` is 49 ns with 1 tiny allocation on an existing entry.
- **R8** — numbers recorded here and in `plan/tasks/12-history-frecency.md` Notes.
- **P4 (no regression)** — `blood bench -k launch` after task 12: medians 191.3–248.1 µs, p95
  192.2–292.8 µs (task 10: 217.7–232.3 µs median, 220.7–326.9 µs p95 — same query path, shared
  machine noise). `blood run --release bloodtoys.launchbench.main -- --iterations 2000`: p99
  0.266–0.278 ms across `f`, `fi`, `fire`, `firef`, `zzzz`, all PASS against P4's 33 ms p99 gate.
  No rank/score/provider hot-path code changed in this task.

## Audit fixes (task 21, 2026-12-29)

Baseline recorded on HEAD `be4c99d` before editing; after numbers are from the final Part A + Part B
tree. Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25; `blood bench` builds `-O3`.
Run-to-run noise on this shared machine is ~10–20%, so the launch medians/p95 below are flat
within noise; the new provider benchmark covers the item 11 `PreparedBatch` speed-rule path (a
5,000-app provider returning its own ranked top `ctx.max_results` through `query`).

### `blood bench -k launch` (median / p95 ns)

| Benchmark | Baseline | After |
|---|---|---|
| `bench_launch_query_f` | 182,451 / 206,305 | 201,523 / 204,359 |
| `bench_launch_query_fi` | 221,104 / 230,609 | 227,749 / 229,763 |
| `bench_launch_query_fire` | 239,682 / 418,538 | 228,703 / 231,971 |
| `bench_launch_query_firef` | 235,115 / 300,625 | 226,721 / 229,625 |
| `bench_launch_query_zzzz` | 213,928 / 229,592 | 212,150 / 232,214 |
| `bench_launch_provider_query_fire` (new) | — | 263,930 / 353,742 |

### `blood bench -k history` (median / p95 ns)

| Benchmark | Baseline | After |
|---|---|---|
| `bench_history_defaults` | 1,227.3 / 1,251.7 | 1,428.8 / 1,602.6 |
| `bench_history_parse` | 25,798 / 26,992 | 26,141 / 26,734 |
| `bench_history_record_use` | 49.70 / 54.88 | 45.84 / 48.18 |
| `bench_history_search_hit` | 6,882.2 / 7,141.0 | 6,631.3 / 6,943.1 |
| `bench_history_search_miss` | 5,535.7 / 5,843.9 | 5,549.7 / 5,827.8 |
| `bench_history_serialize` | 31,615 / 32,705 | 24,980 / 25,642 |

### `blood run --release bloodtoys.launchbench.main -- --iterations 2000` (ms per query)

| Query | Baseline p50 / p95 / p99 | After p50 / p95 / p99 | P4 (p99 ≤ 33 ms) |
|---|---|---|---|
| `f` | 0.175 / 0.216 / 0.247 | 0.194 / 0.235 / 0.283 | PASS |
| `fi` | 0.220 / 0.230 / 0.243 | 0.220 / 0.236 / 0.250 | PASS |
| `fire` | 0.228 / 0.239 / 0.249 | 0.230 / 0.243 / 0.256 | PASS |
| `firef` | 0.227 / 0.243 / 0.259 | 0.227 / 0.241 / 0.251 | PASS |
| `zzzz` | 0.218 / 0.229 / 0.242 | 0.215 / 0.228 / 0.238 | PASS |

Budget check: P4 passes with worst p99 0.283 ms against the 33 ms gate; no launch or history
measurement regresses its budget (history serialize is ~21% faster after replacing the hand-written
insertion sort with `Vec.sort_by`; defaults is +16%, within the shared-machine noise band). R5: the
history `!!` hot path and score kernel are unchanged, and the new item 11 path allocates only the
provider's top-N rows per query. R8: numbers recorded here and in the task 21 `## Notes`.

## Tool host foundation (task 23, 2026-12-29)

Machine: Apple M5, 16 GB RAM, macOS 26.6.2 (arm64), Blood 0.0.25; `blood bench` builds `-O3`.
No launcher query, ranking or provider hot-path code changed in task 23; the launcher is now
started from the registry (`src/core/tools/registry.blood`) and the CLI hand-over/string/restore
services are off the show and keystroke paths. `blood bench -k launch` after task 23 (median / p95 ns):

| Benchmark | After |
|---|---|
| `bench_launch_query_f` | 183,186 / 197,306 |
| `bench_launch_query_fi` | 229,160 / 233,801 |
| `bench_launch_query_fire` | 233,260 / 237,645 |
| `bench_launch_query_firef` | 228,190 / 234,547 |
| `bench_launch_query_zzzz` | 217,913 / 227,656 |
| `bench_launch_provider_query_fire` | 268,542 / 374,300 |

Flat within the shared machine's ~10–20% noise against the task 21 table above; P4 is unchanged
(query pipeline untouched). R8: registry validation and string lookups happen at startup or on
discrete tool/CLI actions, never on the show/keystroke path. `--show` with `[tools.launch]
enabled = false` returned in one process start with no window, hotkey, timer or thread created
(C2 off-means-zero) and logged `bloodtoys start: launch tool is off`; the built macOS binary ran
`--selftest` with the new `tool_registry_valid`, `tool_cli_parser`, `tool_strings` and
`tool_restore_journal` lines in 0.0x s (not a Windows measurement; Windows desktop check pending).
