#!/usr/bin/env bash
# Usage: find-candidates.sh [repo] [max-commits] [window-days]
# Read-only. Prints one line per candidate commit: sha<TAB>reason<TAB>subject
#   type:      Conventional Commits type fix, hotfix or revert
#   message:   no type, and the subject says fix, revert, broke, restore, ...
#   rechanged: no type, at most 40 changed code lines, and at least half of the removed lines
#              were written within the window. Larger untyped commits were mostly features.
# Typed commits other than fix/revert are skipped: in one real repo their "keep"/"instead of"
# wording and their re-changed lines were iteration, not fixes.
set -euo pipefail
cd "${1:-.}"
max="${2:-500}"
window=$(( ${3:-14} * 86400 ))
max_lines=40
fix_type='^(fix|hotfix|revert)(\([^)]*\))?!?: |^Revert "'
any_type='^[a-z]+(\([^)]*\))?!?: '
fix_words='\b(fix(e[sd])?|revert(ed|s)?|bug|broke|broken|regress(ion)?|crash(es|ed)?|wrong|restore[sd]?|again|no longer)\b'
noise='(^|/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|Cargo\.lock)$|\.(snap|svg|min\.js|map|md)$|(^|/)(dist|build|vendor|docs)/'

small_recent_rewrite() {
  local sha=$1 since=$2
  git rev-parse -q --verify "$sha^" >/dev/null || return 1
  git diff --numstat -M "$sha^" "$sha" | awk -v noise="$noise" -v max="$max_lines" '
    $1 != "-" && $3 !~ noise { n += $1 + $2 } END { exit !(n > 0 && n <= max) }' || return 1
  git diff -U0 --no-color -M "$sha^" "$sha" | awk -v noise="$noise" '
    /^--- a\// { path = substr($0, 7); skip = (path ~ noise); next }
    /^--- / { path = ""; next }
    /^@@/ && path != "" && !skip {
      split($2, r, ","); start = substr(r[1], 2); n = (r[2] == "" ? 1 : r[2])
      if (n > 0) ranges[path] = ranges[path] " -L " start ",+" n
    }
    END { for (p in ranges) print p "\t" ranges[p] }' |
    while IFS=$'\t' read -r path ranges; do
      # shellcheck disable=SC2086 # $ranges is a list of -L flags
      git blame --line-porcelain $ranges "$sha^" -- "$path" 2>/dev/null | awk '/^author-time /{ print $2 }'
    done |
    awk -v since="$since" '{ total++ } $1 >= since { recent++ } END { exit !(total > 0 && recent * 2 >= total) }'
}

git log --no-merges -n "$max" --format='%H %at %s' | while read -r sha when subject; do
  reason=""
  if grep -qE "$fix_type" <<<"$subject"; then
    reason="type"
  elif grep -qE "$any_type" <<<"$subject"; then
    continue
  elif grep -qiE "$fix_words" <<<"$subject"; then
    reason=message
  elif small_recent_rewrite "$sha" $(( when - window )); then
    reason=rechanged
  fi
  if [ -n "$reason" ]; then printf '%s\t%s\t%s\n' "${sha:0:9}" "$reason" "$subject"; fi
done
