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
| `Day 01` | 1.2 ± 0.1 |  |  |
| `Day 02` | 1.2 ± 0.1 | +2.3% |  |
| `Day 03` | 1.0 ± 0.1 | -20.8% |  |
| `Day 04` | 1.9 ± 0.0 | +56.2% | (1.6x slower) |
| `Day 05` | 8.0 ± 0.2 | +564.1% | (6.6x slower) |
| `Day 06` | 79.7 ± 11.9 | +6500.1% | (66.0x slower) |
| `Day 07` | 26.8 ± 0.3 | +2114.6% | (22.1x slower) |
| `Day 08` | 1.1 ± 0.1 | -6.1% |  |
| `Day 09` | 81.5 ± 0.8 | +6645.2% | (67.5x slower) |
| `Day 10` | 1.7 ± 0.1 | +39.6% | (1.4x slower) |
| `Day 11` | 7.0 ± 0.1 | +482.6% | (5.8x slower) |
<!--BENCHMARK_END_24-->

## Benchmarks for 2022
<!--BENCHMARK_START_22-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 30.6 ± 1.4 |  |  |
| `Day 02` | 31.0 ± 2.0 | +1.4% |  |
| `Day 03` | 33.0 ± 3.0 | +8.1% |  |
| `Day 04` | 41.7 ± 3.9 | +36.5% | (1.4x slower) |
| `Day 05` | 31.9 ± 1.1 | +4.4% |  |
| `Day 06` | 33.2 ± 1.9 | +8.6% |  |
| `Day 07` | 32.3 ± 3.5 | +5.8% |  |
| `Day 08` | 66.8 ± 2.2 | +118.6% | (2.2x slower) |
<!--BENCHMARK_END_22-->

## Benchmarks for 2023
<!--BENCHMARK_START_23-->
| Command | Mean Wall Time [ms] | Change | Factor |
|:---|---:|---:|:---|
| `Day 01` | 38.5 ± 2.0 |  |  |
| `Day 02` | 33.7 ± 5.7 | -12.4% |  |
| `Day 03` | 37.7 ± 1.2 | -2.1% |  |
| `Day 04` | 32.1 ± 1.7 | -16.8% |  |
| `Day 05` | 52.6 ± 1.3 | +36.6% | (1.4x slower) |
| `Day 06` | 30.8 ± 2.2 | -20.1% |  |
| `Day 07` | 34.8 ± 1.5 | -9.7% |  |
| `Day 08` | 88.3 ± 2.7 | +129.3% | (2.3x slower) |
| `Day 09` | 42.3 ± 2.2 | +9.9% |  |
| `Day 11` | 504.8 ± 21.2 | +1210.5% | (13.1x slower) |
| `Day 13` | 196.7 ± 2.8 | +410.7% | (5.1x slower) |
| `Day 14` | 5639.4 ± 66.5 | +14540.1% | (146.4x slower) |
| `Day 15` | 39.2 ± 0.7 | +1.8% |  |
| `Day 16` | 2139.9 ± 15.1 | +5455.2% | (55.6x slower) |
<!--BENCHMARK_END_23-->
