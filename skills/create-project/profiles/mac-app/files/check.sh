#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v swiftlint >/dev/null; then
  echo "swiftlint is not on PATH. Install it, then rerun ./check.sh." >&2
  exit 1
fi

swiftlint lint
swift build
swift test
