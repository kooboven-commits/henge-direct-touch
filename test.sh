#!/usr/bin/env bash
set -euo pipefail
patchdir="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp/test_tablet" "$tmp/test_input"; rmdir "$tmp"' EXIT
clang -std=c11 -Wall -Wextra -Werror -I"$1/devices" "$patchdir/test_tablet.c" -o "$tmp/test_tablet"
"$tmp/test_tablet"
swiftc "$1/ios/Henge/DirectTouchInput.swift" "$patchdir/test_input.swift" -o "$tmp/test_input"
"$tmp/test_input"
