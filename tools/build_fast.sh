#!/usr/bin/env bash
# Builds the `blu` command with a profile of the scripts in `blu/corpus/speed`, which makes it faster:
#
#     tools/build_fast.sh [OUT]        writes .blood/blu-fast unless OUT says where
#
# Needs llvm-profdata, which comes with Xcode and with LLVM. Run `./check.sh --prepare` first.
# The scripts in `tools/speed` compare builds, so they must not be part of the profile.
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:-.blood/blu-fast}
if command -v llvm-profdata >/dev/null; then profdata=(llvm-profdata); else profdata=(xcrun llvm-profdata); fi
mkdir -p .blood
work=$(mktemp -d "$PWD/.blood/profile.XXXXXX")
trap 'rm -rf "$work"' EXIT

blood build blu.cli.main --release --pgo generate="$work" -o "$work/blu"
for script in blu/corpus/speed/*.luau; do
    # Some of them have type errors, which would keep `blu run` from running them.
    { echo '--!nocheck'; cat "$script"; } > "$work/script.luau"
    for _ in 1 2 3 4 5; do LLVM_PROFILE_FILE="$work/%p.profraw" "$work/blu" run "$work/script.luau" > /dev/null; done
done
"${profdata[@]}" merge -o "$work/blu.profdata" "$work"/*.profraw
blood build blu.cli.main --release --pgo use="$work/blu.profdata" -o "$out"
