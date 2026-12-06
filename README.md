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
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 1.2 ± 0.0 |  |  |
| `Day 02` | 1.2 ± 0.0 | +2.7% |  |
| `Day 03` | 1.0 ± 0.0 | -19.4% |  |
| `Day 04` | 1.9 ± 0.1 | +58.7% | (1.6x slower) |
| `Day 05` | 8.0 ± 0.1 | +568.2% | (6.7x slower) |
| `Day 06` | 70.3 ± 1.9 | +5786.9% | (58.9x slower) |
| `Day 07` | 26.5 ± 0.4 | +2114.8% | (22.1x slower) |
| `Day 08` | 1.1 ± 0.0 | -5.9% |  |
| `Day 09` | 81.7 ± 1.2 | +6741.7% | (68.4x slower) |
| `Day 10` | 1.7 ± 0.1 | +40.8% | (1.4x slower) |
| `Day 11` | 7.0 ± 0.1 | +487.6% | (5.9x slower) |
<!--BENCHMARK_END_24-->

## Benchmarks for 2022
<!--BENCHMARK_START_22-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 19.4 ± 0.9 |  |  |
| `Day 02` | 20.2 ± 0.7 | +4.3% |  |
| `Day 03` | 20.4 ± 0.6 | +5.3% |  |
| `Day 04` | 27.5 ± 1.0 | +42.2% | (1.4x slower) |
| `Day 05` | 20.3 ± 0.8 | +5.1% |  |
| `Day 06` | 21.1 ± 0.8 | +8.8% |  |
| `Day 07` | 19.5 ± 0.9 | +0.7% |  |
| `Day 08` | 54.0 ± 2.0 | +179.1% | (2.8x slower) |
<!--BENCHMARK_END_22-->

## Benchmarks for 2023
<!--BENCHMARK_START_23-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 36.3 ± 1.3 |  |  |
| `Day 02` | 30.2 ± 1.7 | -17.0% |  |
| `Day 03` | 36.3 ± 1.1 | -0.2% |  |
| `Day 04` | 30.5 ± 1.2 | -16.1% |  |
| `Day 05` | 49.9 ± 1.1 | +37.5% | (1.4x slower) |
| `Day 06` | 28.1 ± 0.5 | -22.5% |  |
| `Day 07` | 33.4 ± 1.8 | -7.9% |  |
| `Day 08` | 84.5 ± 1.3 | +132.6% | (2.3x slower) |
| `Day 09` | 39.2 ± 1.6 | +7.9% |  |
| `Day 11` | 497.6 ± 9.5 | +1270.2% | (13.7x slower) |
| `Day 13` | 195.1 ± 4.4 | +437.1% | (5.4x slower) |
| `Day 14` | 5655.0 ± 114.3 | +15471.0% | (155.7x slower) |
| `Day 15` | 37.1 ± 0.5 | +2.2% |  |
| `Day 16` | 2114.2 ± 19.0 | +5721.5% | (58.2x slower) |
<!--BENCHMARK_END_23-->
