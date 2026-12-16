#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
mkdir -p src
printf '{"type":"module"}\n' > package.json
commit() { # day message
  local when="2026-01-01T12:00:00Z"
  when=$(date -u -j -v+"$1"d -f %Y-%m-%dT%H:%M:%SZ "$when" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "2026-01-01 12:00 +$1 days" +%Y-%m-%dT%H:%M:%SZ)
  git add -A
  GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit -q -m "$2"
}
loader() { # name
  cat > "src/$1.js" <<JS
export function load$1(storage) {
  return JSON.parse(storage.getItem("$1"));
}
JS
}
checked_loader() { # name fallback
  cat > "src/$1.js" <<JS
export function load$1(storage) {
  const raw = storage.getItem("$1");
  if (raw === null) return $2;
  try {
    const value = JSON.parse(raw);
    return typeof value === "object" && value !== null ? value : $2;
  } catch {
    return $2;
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
