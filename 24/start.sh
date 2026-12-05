#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"
BIN_NAME=$(day_bin "$@")
exec just new "$((10#${BIN_NAME#day}))"
