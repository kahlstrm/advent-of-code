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
| 2022 | `22/1.py` | `22/1.txt` (or `22/1.example.txt` with `--example`) |
| 2023 | `23/day1.py` | `23/day1.txt` (or `23/day1.example.txt` with `--example`) |
| 2024 | `24/src/bin/day01.rs` | `24/src/inputs/day01` (or `24/src/inputs/day01.example` with `--example`) |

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
| `Day 02` | 1.2 ± 0.1 | +2.4% |  |
| `Day 03` | 0.9 ± 0.0 | -20.1% |  |
| `Day 04` | 1.9 ± 0.0 | +57.6% | (1.6x slower) |
| `Day 05` | 8.0 ± 0.3 | +575.7% | (6.8x slower) |
| `Day 06` | 69.9 ± 0.6 | +5815.5% | (59.2x slower) |
| `Day 07` | 26.9 ± 1.8 | +2174.9% | (22.7x slower) |
| `Day 08` | 1.1 ± 0.0 | -6.4% |  |
| `Day 09` | 80.9 ± 0.6 | +6747.4% | (68.5x slower) |
| `Day 10` | 1.7 ± 0.0 | +41.0% | (1.4x slower) |
| `Day 11` | 7.1 ± 0.1 | +503.2% | (6.0x slower) |
<!--BENCHMARK_END_24-->

## Benchmarks for 2022
<!--BENCHMARK_START_22-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 27.5 ± 0.3 |  |  |
| `Day 02` | 29.1 ± 0.7 | +5.6% |  |
| `Day 03` | 29.3 ± 0.4 | +6.2% |  |
| `Day 04` | 36.8 ± 1.5 | +33.7% | (1.3x slower) |
| `Day 05` | 28.9 ± 0.3 | +4.8% |  |
| `Day 06` | 29.5 ± 0.3 | +7.1% |  |
| `Day 07` | 28.0 ± 0.3 | +1.5% |  |
| `Day 08` | 62.2 ± 1.0 | +125.7% | (2.3x slower) |
<!--BENCHMARK_END_22-->

## Benchmarks for 2023
<!--BENCHMARK_START_23-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 35.6 ± 0.4 |  |  |
| `Day 02` | 28.4 ± 0.3 | -20.1% |  |
| `Day 03` | 34.9 ± 0.4 | -1.9% |  |
| `Day 04` | 29.7 ± 0.6 | -16.7% |  |
| `Day 05` | 48.9 ± 0.6 | +37.2% | (1.4x slower) |
| `Day 06` | 27.9 ± 0.7 | -21.6% |  |
| `Day 07` | 31.7 ± 0.4 | -11.1% |  |
| `Day 08` | 84.0 ± 1.2 | +135.9% | (2.4x slower) |
| `Day 09` | 38.6 ± 0.7 | +8.3% |  |
| `Day 11` | 481.3 ± 2.2 | +1251.2% | (13.5x slower) |
| `Day 13` | 190.5 ± 1.6 | +434.9% | (5.3x slower) |
| `Day 14` | 5570.1 ± 43.2 | +15538.0% | (156.4x slower) |
| `Day 15` | 36.8 ± 0.5 | +3.3% |  |
| `Day 16` | 2096.3 ± 13.3 | +5785.5% | (58.9x slower) |
<!--BENCHMARK_END_23-->
