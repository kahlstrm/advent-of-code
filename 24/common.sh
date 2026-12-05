# Shared by the 2024 Bash helpers.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")" || exit 1

day_bin() {
    if (( $# > 1 )); then
        echo "Expected at most one day argument" >&2
        return 1
    fi
    local day=${1-$(date +%d)}
    if [[ ! $day =~ ^(0?[1-9]|1[0-9]|2[0-5])$ ]]; then
        echo "Expected a day from 1 to 25, got '$day'" >&2
        return 1
    fi
    printf 'day%02d\n' "$((10#$day))"
}
