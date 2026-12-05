#!/usr/bin/env bash
set -euo pipefail

OUTPUT_FILE="${1:-}"
MARKDOWN_ARG=()

if [ -n "$OUTPUT_FILE" ]; then
    [[ $OUTPUT_FILE == /* ]] || OUTPUT_FILE="$PWD/$OUTPUT_FILE"
    MARKDOWN_ARG=(--export-markdown "$OUTPUT_FILE")
fi
source "$(dirname -- "$0")/common.sh"

commands=()
names=()
for file in src/bin/*.rs; do
    BIN_NAME=$(basename "$file" .rs)
    cargo build -q --release --bin "$BIN_NAME"
    names+=("-nDay $((10#${BIN_NAME#day}))")
    commands+=("${CARGO_TARGET_DIR:-target}/release/$BIN_NAME")
done

hyperfine --warmup 5 -N "${names[@]}" "${commands[@]}" "${MARKDOWN_ARG[@]}"
