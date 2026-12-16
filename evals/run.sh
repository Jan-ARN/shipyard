#!/usr/bin/env bash
# Usage: evals/run.sh [--tag fast|web|slow] [--case <name>] [--runs N] [--model <id>] [--without <part>]... ...
# Runs are sandboxed temp workspaces; Bash/Edit/Write/web are granted only there.
# --without skills/less-code (or rules/craft.md, agents/breaker.md, hooks/commit-reminder.sh) runs the suite on a
# copy of the plugin without that part; compare with a normal run to see whether the part carries weight.
# `claude plugin eval` can only drop the whole plugin (--ablation), not one part. A removed hook script fails
# without blocking.
set -euo pipefail
cd "$(dirname "$0")/.."
plugin=. args=() without=()
while (($#)); do
  if [[ $1 == --without ]]; then without+=("$2"); shift 2; else args+=("$1"); shift; fi
done
if ((${#without[@]})); then
  plugin=$(mktemp -d)
  trap 'rm -rf "$plugin"' EXIT
  rsync -a --exclude .git --exclude evals/results . "$plugin"
  for part in "${without[@]}"; do rm -r "${plugin:?}/$part"; done
  label=$(IFS=+; echo "${without[*]//\//-}")
  out="$PWD/evals/results/$(date -u +%Y-%m-%dT%H-%M-%S)-without-$label"
  args+=(--output-dir "$out" --report "$out/report.html")
fi
claude plugin eval "$plugin" --scaffold --trust-plugin --no-publish --threshold 0.8 -j 4 --judge-model sonnet \
  --allow-tools Edit Write Bash WebSearch WebFetch ${args[@]+"${args[@]}"}
