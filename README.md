# advent-of-code

My solutions for [Advent of Code](https://adventofcode.com/) problems with varying languages.

## Running a solution

Enter the dev shell with `nix develop` (provides `just`, `hyperfine`, `curl`, Python, and Rust — or install those tools directly). Run `just` to list available commands.

| Command | Behavior |
| --- | --- |
| `just init 26 python` / `just init 26 rust` | Initialize a new year for a supported language. |
| `just new` / `just run` | Scaffold or run today's day in December, using your local date. |
| `just new 8` / `just run 8` | Select day 8 of the current December. |
| `just new 24 8` / `just run 24 8` | Select a year and day explicitly, in any month. |
| `just run 24 8 --example` | Run against that day's `.example` / `.example.txt` file (or pass any input path). |
| `just bench 24` / `just bench 24 out.md` | Benchmark a year with Hyperfine (optionally exporting markdown). |
| `just test` / `just test 24` | Run all tests (workflow, shared, and every year) or a single year's tests. |

The root `justfile` delegates directly to each year's `<YY>/justfile`, so you can also run `just new 8`, `just run 8`, `just bench`, or `just test` from inside a year directory. Shared helpers and day templates live in `shared/python/` (`aoc_input.py`, `template.py`) and `shared/rust/` (`aoc-shared`, `template.rs`).

If `AOC_SESSION` is set in your environment or a gitignored `.env` file, `just new` and `just bench` automatically fetch missing puzzle inputs from Advent of Code (never overwriting existing non-empty inputs). Pushes to `main` also run `.github/workflows/bench.yml` to refresh the benchmark tables below.

| Year | Day 1 solution | Day 1 input |
| --- | --- | --- |
| 2022 | `22/1.py` | `22/1.txt` |
| 2023 | `23/day1.py` | `23/day1.txt` (or `23/day1.example.txt` with `--example`) |
| 2024 | `24/src/bin/day01.rs` | `24/src/inputs/day01` (or `24/src/inputs/day01.example` with `--example`) |

For 2024, `./24/run_day.sh 1 -r` runs a single day in release mode, `./24/run_all.sh` runs all days in release mode, and `./24/bench_day.sh 1` / `./24/bench_all.sh results.md` benchmark with Hyperfine.

## Adding a new language

1. Add the language's compiler/interpreter package to `devShells.default.packages` in `flake.nix`.
2. Create `shared/<lang>/template.<ext>` and `shared/<lang>/lang.just` importing `../year.just` (example for TypeScript/Bun):
   ```just
   import '../year.just'

   src_fmt   := "day{dd}.ts"
   inp_fmt   := "inputs/day{dd}.txt"
   template  := "../shared/ts/template.ts"
   run_cmd   := "bun run {src} {inp}"
   build_cmd := ""  # optional: run once per day before hyperfine (e.g. release build)
   bench_cmd := ""  # optional: defaults to run_cmd
   test_cmd  := "bun test"
   ```
   Leaving `build_cmd` and `bench_cmd` empty (or omitting them) benchmarks `run_cmd` directly; see `shared/rust/lang.just` for a compiled example. Including `{inp}` in `run_cmd` enables automatic `--example` / `-e` / custom path resolution.
3. Run `just init 26 <lang>` — it creates `26/justfile` with a single `import '../shared/<lang>/lang.just'`.

## Benchmarks for 2024
<!--BENCHMARK_START_24-->
| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Day 01` | 3.0 ± 0.4 | 2.6 | 4.7 | 1.04 ± 0.17 |
| `Day 02` | 3.2 ± 0.3 | 2.8 | 4.8 | 1.09 ± 0.16 |
| `Day 03` | 2.9 ± 0.3 | 2.5 | 4.4 | 1.00 |
| `Day 04` | 3.6 ± 0.4 | 3.2 | 5.3 | 1.25 ± 0.19 |
| `Day 05` | 9.6 ± 0.7 | 8.8 | 15.7 | 3.29 ± 0.44 |
| `Day 06` | 20.3 ± 1.3 | 17.6 | 24.6 | 6.99 ± 0.90 |
| `Day 07` | 20.5 ± 0.4 | 19.7 | 21.6 | 7.05 ± 0.80 |
| `Day 08` | 3.1 ± 0.5 | 2.7 | 7.8 | 1.07 ± 0.20 |
| `Day 09` | 77.0 ± 0.8 | 76.3 | 81.3 | 26.50 ± 2.97 |
| `Day 10` | 3.5 ± 0.4 | 3.1 | 5.2 | 1.20 ± 0.19 |
| `Day 11` | 8.1 ± 0.3 | 7.7 | 9.8 | 2.79 ± 0.33 |
<!--BENCHMARK_END_24-->
