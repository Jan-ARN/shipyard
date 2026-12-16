#!/usr/bin/env bash
# Usage: find-candidates.sh <repo> | hotspots.sh <repo> [min-fixes]
# Read-only. Prints score<TAB>fix-commits<TAB>lines<TAB>path, highest first.
# Only files that still exist; tests, generated and lock files are left out because
# fixes add tests and regenerate types, which says nothing about where bugs live.
set -euo pipefail
cd "${1:-.}"
min="${2:-3}"
skip='(^|/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|Cargo\.lock)$|\.(snap|svg|min\.js|map|md|d\.ts)$|(^|/)(dist|build|vendor|docs|e2e|__tests__)/|\.(test|spec)\.'

cut -f1 | while read -r sha; do git show --no-renames --format= --name-only "$sha"; done |
  { grep -vE "$skip" || true; } | sort | uniq -c |
  while read -r fixes path; do
    if [ "$fixes" -ge "$min" ] && [ -f "$path" ]; then
      lines=$(wc -l < "$path")
      printf '%d\t%d\t%d\t%s\n' $(( fixes * lines )) "$fixes" "$lines" "$path"
    fi
  done | sort -rn
