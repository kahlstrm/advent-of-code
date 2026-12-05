#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

bin=$(day_bin "$@")
cargo build -q --release --bin "$bin"
hyperfine --warmup 5 -N "${CARGO_TARGET_DIR:-target}/release/$bin"
