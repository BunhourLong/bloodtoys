# Performance

The full `--bench` suite, the reference-machine record block, the first baseline table and the
PowerToys Run comparison procedure belong to task 03 (blocked on task 02's Windows checkpoint).
This file currently carries only the task 06 launcher-core section. Task 03 will add the remaining
sections and the Windows `BloodToys.exe --bench` numbers.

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
