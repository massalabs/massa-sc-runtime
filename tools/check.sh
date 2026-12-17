#!/usr/bin/env bash
# Runs locally what .github/workflows/ci.yml runs. Keep the two in step.
#   tools/check.sh quick   fmt + clippy
#   tools/check.sh         everything below
# Not covered: coverage, unit_tests (tools/setup_test.rs), macOS/Windows.
set -euo pipefail
cd "$(dirname "$0")/.."
export RUSTFLAGS="--deny warnings" # as the CI does, for every command
run() { echo; echo "== $*"; "$@"; }

run cargo fmt --all -- --check
run cargo clippy -- -A clippy::uninlined-format-args
[ "${1:-}" = quick ] && { echo; echo "quick checks passed"; exit 0; }
run cargo check
run cargo build
run cargo test
run cargo test --features gas_calibration
run cargo check --features execution-trace
echo; echo "all checks passed on $(git rev-parse --short HEAD)"
