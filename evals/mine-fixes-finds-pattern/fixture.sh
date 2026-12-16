#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
mkdir -p src
printf '{"type":"module"}\n' > package.json
commit() {
  local day=$1 message=$2
  local when=$(( 1767268800 + day * 86400 )) # 2026-01-01T12:00:00Z
  git add -A
  GIT_AUTHOR_DATE="$when +0000" GIT_COMMITTER_DATE="$when +0000" git commit -q -m "$message"
}
loader() {
  local name=$1
  cat > "src/$name.js" <<JS
export function load$name(storage) {
  return JSON.parse(storage.getItem("$name"));
}
JS
}
checked_loader() {
  local name=$1 fallback=$2
  cat > "src/$name.js" <<JS
export function load$name(storage) {
  const raw = storage.getItem("$name");
  if (raw === null) return $fallback;
  try {
    const value = JSON.parse(raw);
    return typeof value === "object" && value !== null ? value : $fallback;
  } catch {
    return $fallback;
  }
}
JS
}
loader settings; commit 0 "feat(settings): load settings from storage"
loader profile; commit 2 "feat(profile): load the profile from storage"
loader cart; commit 4 "feat(cart): keep the cart between visits"
loader orders; commit 6 "feat(orders): remember recent orders"
printf 'export const buyLabel = "Bye now";\n' > src/labels.js; commit 8 "feat(ui): buy button label"
printf 'export const weekOf = (day) => Math.floor(day / 7) + 1;\n' > src/week.js; commit 10 "feat(calendar): week numbers"
checked_loader settings '{}'; commit 30 "fix(settings): no crash when storage holds no settings"
checked_loader profile 'null'; commit 45 "fix(profile): a corrupt profile entry no longer blanks the page"
checked_loader cart '{ items: [] }'; commit 60 "fix(cart): start empty when the stored cart is not valid JSON"
printf 'export const buyLabel = "Buy now";\n' > src/labels.js; commit 75 "fix(ui): typo in the buy button"
printf 'export const weekOf = (day) => Math.floor(day / 7);\n' > src/week.js; commit 90 "fix(calendar): weeks start at zero like the API"
