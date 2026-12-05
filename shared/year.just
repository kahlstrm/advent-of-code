set positional-arguments
set allow-duplicate-variables

year      := file_name(justfile_directory())
build_cmd := ""
bench_cmd := ""
warmup    := "3"

new day:
    #!/usr/bin/env bash
    set -euo pipefail
    d="$((10#{{day}}))"
    dd=$(printf '%02d' "$d")
    src="{{src_fmt}}"; src="${src//\{d\}/$d}"; src="${src//\{dd\}/$dd}"
    inp="{{inp_fmt}}"; inp="${inp//\{d\}/$d}"; inp="${inp//\{dd\}/$dd}"
    mkdir -p "$(dirname "$src")" "$(dirname "$inp")"
    just -f ../justfile _fetch-input "{{year}}" "$d" "$PWD/$inp"
    [[ -f "$src" ]] || cp "{{template}}" "$src"
    printf '%s\n%s\n' "$inp" "$src"

run day *args:
    #!/usr/bin/env bash
    set -euo pipefail
    d="$((10#{{day}}))"; shift
    dd=$(printf '%02d' "$d")
    src="{{src_fmt}}"; src="${src//\{d\}/$d}"; src="${src//\{dd\}/$dd}"
    inp="{{inp_fmt}}"; inp="${inp//\{d\}/$d}"; inp="${inp//\{dd\}/$dd}"
    [[ -f "$src" ]] || { echo "No solution for day $d: $src" >&2; exit 1; }
    cmd="{{run_cmd}}"
    if [[ "$cmd" == *"{inp}"* ]]; then
        if [[ "${1:-}" == "--example" || "${1:-}" == "-e" ]]; then
            base="${inp##*/}"
            [[ "$base" == *.* ]] && inp="${inp%.*}.example.${base##*.}" || inp="${inp}.example"
            shift
        elif [[ -n "${1:-}" && "$1" != -* ]]; then
            inp="$1"; shift
        fi
        [[ -f "$inp" ]] || { echo "Missing puzzle input: $inp" >&2; exit 1; }
        printf -v qinp '%q' "$inp"
        cmd="${cmd//\{inp\}/$qinp}"
    fi
    cmd="${cmd//\{d\}/$d}"; cmd="${cmd//\{dd\}/$dd}"; cmd="${cmd//\{src\}/$src}"
    exec bash -c "$cmd \"\$@\"" -- "$@"

bench out="":
    #!/usr/bin/env bash
    set -euo pipefail
    out="${1:-}"
    md=()
    [[ -z "$out" ]] || md=(--export-markdown "$out")
    names=()
    cmds=()
    for d in $(seq 1 25); do
        dd=$(printf '%02d' "$d")
        src="{{src_fmt}}"; src="${src//\{d\}/$d}"; src="${src//\{dd\}/$dd}"
        [[ -f "$src" ]] || continue
        inp="{{inp_fmt}}"; inp="${inp//\{d\}/$d}"; inp="${inp//\{dd\}/$dd}"
        [[ -s "$inp" || ( -z "${AOC_SESSION:-}" && -z "${CI:-}" ) ]] || just -f ../justfile _fetch-input "{{year}}" "$d" "$PWD/$inp"
        [[ -s "$inp" ]] || continue
        if [[ -n "{{build_cmd}}" ]]; then
            bcmd="{{build_cmd}}"
            bcmd="${bcmd//\{d\}/$d}"; bcmd="${bcmd//\{dd\}/$dd}"; bcmd="${bcmd//\{src\}/$src}"; bcmd="${bcmd//\{inp\}/$inp}"
            bash -c "$bcmd"
        fi
        rcmd="{{ if bench_cmd != '' { bench_cmd } else { run_cmd } }}"
        rcmd="${rcmd//\{d\}/$d}"; rcmd="${rcmd//\{dd\}/$dd}"; rcmd="${rcmd//\{src\}/$src}"; rcmd="${rcmd//\{inp\}/$inp}"
        names+=("-n" "Day $dd")
        cmds+=("$rcmd")
    done
    (( ${#cmds[@]} > 0 )) || { echo "No benchmarkable days in {{year}}/ (inputs missing)" >&2; exit 0; }
    hyperfine --warmup "{{warmup}}" -N "${names[@]}" "${cmds[@]}" "${md[@]}"

test:
    #!/usr/bin/env bash
    set -euo pipefail
    bash -c '{{test_cmd}}'
