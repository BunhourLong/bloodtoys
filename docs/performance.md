# Performance

The full `--bench` suite, the reference-machine record block, the first baseline table and the
PowerToys Run comparison procedure belong to task 03 (blocked on task 02's Windows checkpoint).
This file currently carries the task 06 launcher-core section, the task 07 calculator-provider
section, the task 10 quick-commands-provider section, and the task 12 history/frecency section.
Task 03 will add the remaining sections and the Windows `BloodToys.exe --bench` numbers.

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

The `BloodToys.exe --bench` P4 row and the Windows run belong to task 03's `src/perf` harness,
which does not exist yet because task 03 depends on task 02 (blocked on user push approval + the
real Windows desktop check). When task 03 lands, its P4 row should call this real pipeline
(`launch_fixture_candidates(5000)` → `prepared_batch_new(...)` once, then `prepared_batch_query`
per keystroke) instead of the placeholder filter; the fixture and pipeline are package-private in
`namespace bloodtoys`, like the rest of this pure core. Until then no Windows in-process number is
claimed here.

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
