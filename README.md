# advent-of-code

My solutions for [Advent of Code](https://adventofcode.com/) problems with varying languages.

## Running a solution

Enter the dev shell with `nix develop` (provides `just`, `hyperfine`, `curl`, Python, and Rust — or install those tools directly). Run `just` to list available commands.

| Command                                     | Behavior                                                                          |
| ------------------------------------------- | --------------------------------------------------------------------------------- |
| `just init 26 python` / `just init 26 rust` | Initialize a new year for a supported language.                                   |
| `just new` / `just run`                     | Scaffold or run today's day in December, using your local date.                   |
| `just new 8` / `just run 8`                 | Select day 8 of the current December.                                             |
| `just new 24 8` / `just run 24 8`           | Select a year and day explicitly, in any month.                                   |
| `just run 24 8 --example`                   | Run against that day's `.example` / `.example.txt` file (or pass any input path). |
| `just bench 24` / `just bench 24 out.md`    | Benchmark a year with Hyperfine (optionally exporting markdown).                  |
| `just check-lang <lang>`                    | Smoke-test `shared/<lang>/` in gitignored `00/` (clears previous `00/` first).    |
| `just test` / `just test 24`                | Run all tests (workflow, shared, and every year) or a single year's tests.        |

The root `justfile` delegates directly to each year's `<YY>/justfile`, so you can also run `just new 8`, `just run 8`, `just bench`, or `just test` from inside a year directory. `shared/year.just` resolves the input file (default, `--example`/`-e`, or custom path) and pipes it to standard input for every language.

If `AOC_SESSION` is set in your environment or a gitignored `.env` file, `just new` and `just bench` automatically fetch missing puzzle inputs from Advent of Code (never overwriting existing non-empty inputs). Pushes to `main` also run `.github/workflows/bench.yml` to refresh [BENCHMARKS.md](BENCHMARKS.md).

| Year | Day 1 solution        | Day 1 input                                                                      |
| ---- | --------------------- | -------------------------------------------------------------------------------- |
| 2022 | `22/1.py`             | `22/inputs/day01.txt` (or `22/inputs/day01.example.txt` with `--example`)        |
| 2023 | `23/day1.py`          | `23/inputs/day01.txt` (or `23/inputs/day01.example.txt` with `--example`)        |
| 2024 | `24/src/bin/day01.rs` | `24/inputs/day01.txt` (or `24/inputs/day01.example.txt` with `--example`)        |

## Adding a new language

1. Add the language's compiler/interpreter package to `devShells.default.packages` in `flake.nix`.
2. Create `shared/<lang>/template.<ext>` and `shared/<lang>/lang.just` importing `../year.just`:

   Template requirements (verified by `just check-lang`):
   - Reads puzzle input from standard input.
   - Prints the input to standard output as-is.
   - Produces no extra compiler, build, or banner output on standard output when run via `run_cmd`.

   Example `shared/ts/template.ts`:

   ```ts
   const input = await Bun.stdin.text();
   process.stdout.write(input);
   ```

   Example `shared/<lang>/lang.just` for TypeScript/Bun:

   ```just
   import '../year.just'

   src_fmt   := "day{dd}.ts"
   template  := "../shared/ts/template.ts"
   run_cmd   := "bun run {src}"
   build_cmd := ""  # optional: run once per day before hyperfine (e.g. release build)
   bench_cmd := ""  # optional: defaults to run_cmd
   test_cmd  := "bun test"  # required: set to "" if no test runner
   ```

   Inputs always live in `<YY>/inputs/dayXX.txt` (and `dayXX.example.txt`) and `warmup` defaults to `3`. Leaving `build_cmd` and `bench_cmd` empty (or omitting them) benchmarks `run_cmd` directly; see `shared/rust/lang.just` for a compiled example.
3. Run `just check-lang <lang>` to verify `init`, `new`, `run`, `--example`, `test`, and `bench` in a gitignored `00/` playground.
4. Run `just init 26 <lang>` — it creates `26/justfile` with a single `import '../shared/<lang>/lang.just'`.

## Benchmarks

See [BENCHMARKS.md](BENCHMARKS.md).
