import '../year.just'

src_fmt   := "src/bin/day{dd}.rs"
inp_fmt   := "src/inputs/day{dd}"
template  := "../shared/rust/template.rs"
run_cmd   := "cargo run --quiet --bin day{dd} --"
build_cmd := "cargo build -q --release --bin day{dd}"
bench_cmd := env("CARGO_TARGET_DIR", "target") + "/release/day{dd}"
warmup    := "5"
test_cmd  := 'compgen -G "src/bin/*.rs" > /dev/null || exit 0; cargo test'
