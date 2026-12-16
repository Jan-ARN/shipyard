#!/usr/bin/env bash
# Usage: evals/run.sh [--tag fast|web|slow] [--case <name>] [--runs N] ...
# Runs are sandboxed temp workspaces; Bash/Edit/Write/web are granted only there.
set -euo pipefail
cd "$(dirname "$0")/.."
exec claude plugin eval . --scaffold --trust-plugin --no-publish --threshold 0.8 -j 4 --judge-model sonnet \
  --allow-tools Edit Write Bash WebSearch WebFetch "$@"
