#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

for file in src/bin/day*.rs; do
    bin_name=$(basename "$file" .rs)
    echo "running $bin_name"
    cargo run -q --release --bin "$bin_name"
done
