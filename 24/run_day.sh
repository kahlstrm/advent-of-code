#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

days=()
flags=()
for arg in "$@"; do
    if [[ $arg == -r ]]; then
        flags=(--release)
    else
        days+=("$arg")
    fi
done
if (( ${#days[@]} > 1 )); then
    echo "Usage: $0 [DAY] [-r]" >&2
    exit 1
fi
bin=$(day_bin "${days[@]}")
cargo run "${flags[@]}" --bin "$bin"
