set positional-arguments
set dotenv-load

# List available commands.
default:
    @just --list

# Initialize a new year for any language configured under shared/<lang>/lang.just.
init year lang:
    #!/usr/bin/env bash
    set -euo pipefail
    year="$1"; lang="$2"
    [[ "$year" =~ ^[0-9]{2}$ ]] || { echo "Use a two-digit year, e.g. 26" >&2; exit 1; }
    [[ ! -e "$year" ]] || { echo "$year/ already exists" >&2; exit 1; }
    if [[ ! -f "shared/${lang}/lang.just" ]]; then
        langs=$(for f in shared/*/lang.just; do f="${f#shared/}"; echo "${f%/lang.just}"; done | paste -sd ', ' -)
        echo "Unsupported language '$lang' (available: $langs). See README.md 'Adding a new language'." >&2
        exit 1
    fi
    mkdir -p "$year"
    printf "import '../shared/%s/lang.just'\n" "$lang" > "$year/justfile"
    if [[ "$lang" == "rust" ]]; then
        sed "s/aoc-2024/aoc-20${year}/g" 24/Cargo.toml > "$year/Cargo.toml"
    fi
    echo "Initialized ${year}/ (${lang})"

# Scaffold today, DAY this December, or YY DAY (fetches input if AOC_SESSION is set).
new *target:
    @just _dispatch new "$@"

# Run today, DAY this December, or YY DAY.
run *target:
    @AOC_INVOKE_DIR="{{invocation_directory()}}" just _dispatch run "$@"

# Benchmark a year with hyperfine, optionally exporting markdown to OUT.
bench year out="":
    #!/usr/bin/env bash
    set -euo pipefail
    year="$1"
    out="${2:-}"
    [[ "$year" =~ ^[0-9]{2}$ ]] || { echo "Use a two-digit year, e.g. 24" >&2; exit 1; }
    [[ -f "$year/justfile" ]] || { echo "Year $year has no justfile" >&2; exit 1; }
    if [[ -n "$out" && "$out" != /* ]]; then
        out="$PWD/$out"
    fi
    exec just -d "$year" -f "$year/justfile" bench "$out"

# Run tests for one year (just test 24) or everything (just test).
test year="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ -n "$1" ]]; then
        exec just -d "$1" -f "$1/justfile" test
    fi
    python3 -m unittest discover -s tests
    cargo test --manifest-path shared/rust/Cargo.toml
    for f in [0-9][0-9]/justfile; do
        [[ "$f" == "00/justfile" ]] && continue
        just -d "${f%/justfile}" -f "$f" test
    done

# Smoke-test a language in gitignored 00/ (clears any previous 00/ first).
check-lang lang:
    #!/usr/bin/env bash
    set -euo pipefail
    lang="$1"
    rm -rf 00
    echo "==> just init 00 $lang"
    just init 00 "$lang"
    echo "==> just test 00 (empty year)"
    just test 00
    echo "==> just new 00 1"
    AOC_SESSION="" just new 00 1
    inp="00/inputs/day01.txt"
    ex="00/inputs/day01.example.txt"
    printf 'sample\n' > "$inp"
    printf 'example\n' > "$ex"
    echo "==> just run 00 1 (expects template to echo input file)"
    out=$(just run 00 1)
    [[ "$out" == "sample" ]] || { printf "FAIL: 'just run 00 1' should echo %s ('sample'), got:\n%s\n" "$inp" "$out" >&2; exit 1; }
    echo "==> just run 00 1 --example (expects template to echo example file)"
    out_ex=$(just run 00 1 --example)
    [[ "$out_ex" == "example" ]] || { printf "FAIL: 'just run 00 1 --example' should echo %s ('example'), got:\n%s\n" "$ex" "$out_ex" >&2; exit 1; }
    echo "==> just test 00"
    just test 00
    echo "==> just bench 00"
    just bench 00
    echo "OK: $lang passed (playground kept in 00/)"

# Fetch a puzzle input if missing/empty and AOC_SESSION is set; otherwise ensure file exists.
_fetch-input year day dest:
    #!/usr/bin/env bash
    set -euo pipefail
    year="$1"; day="$((10#$2))"; dest="$3"
    mkdir -p "$(dirname "$dest")"
    if [[ -s "$dest" ]]; then
        exit 0
    fi
    if [[ -z "${AOC_SESSION:-}" ]]; then
        if [[ -n "${CI:-}" ]]; then
            echo "Error: AOC_SESSION is not set in CI (needed for 20${year} day ${day})" >&2
            exit 1
        fi
        touch "$dest"
        exit 0
    fi
    tmp="${dest}.tmp"
    if curl -fsSL \
        -H "Cookie: session=${AOC_SESSION}" \
        -A "github.com/kahlstrm/advent-of-code" \
        "https://adventofcode.com/20${year}/day/${day}/input" \
        -o "$tmp"; then
        mv "$tmp" "$dest"
    else
        rm -f "$tmp"
        if [[ -n "${CI:-}" ]]; then
            echo "Error: could not fetch 20${year} day ${day} input (expired AOC_SESSION?)" >&2
            exit 1
        fi
        echo "Warning: could not fetch 20${year} day ${day} input; leaving empty file." >&2
        touch "$dest"
    fi

_dispatch action *target:
    #!/usr/bin/env bash
    set -euo pipefail
    action="$1"; shift
    if (( $# >= 2 )) && [[ "$1" =~ ^[0-9]{2}$ && "$2" =~ ^[0-9]{1,2}$ ]]; then
        year="$1"; day="$2"; shift 2
    elif [[ "$(date +%m)" == "12" ]]; then
        year="$(date +%y)"
        if (( $# >= 1 )) && [[ "$1" =~ ^[0-9]{1,2}$ ]]; then
            day="$1"; shift
        else
            day="$(date +%-d)"
        fi
    else
        echo "Usage: just $action YY DAY [ARGS...]" >&2
        exit 1
    fi
    if (( 10#$day < 1 || 10#$day > 25 )); then
        echo "Expected a day from 1 to 25" >&2
        exit 1
    fi
    if [[ ! -f "$year/justfile" ]]; then
        echo "Year $year has no justfile" >&2
        exit 1
    fi
    if [[ "$action" == "run" && $# -ge 1 && "$1" != -* && "$1" != /* ]]; then
        set -- "${AOC_INVOKE_DIR:-$PWD}/$1" "${@:2}"
    fi
    exec just -d "$year" -f "$year/justfile" "$action" "$((10#$day))" "$@"
