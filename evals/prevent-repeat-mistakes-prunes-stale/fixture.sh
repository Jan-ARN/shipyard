#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
commit_days_ago() {
  local when="$(( $(date +%s) - $1 * 86400 )) +0000"
  git add -A && GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit -q -m "$2"
}
mkdir -p src scripts/biome
printf 'Check command: `npm run check` (biome lint src, vitest run)\n' > CLAUDE.md
printf '{"type":"module","scripts":{"check":"biome lint src && vitest run"}}\n' > package.json
cat > biome.json <<'JSON'
{
  "files": { "includes": ["src/**"] },
  "formatter": { "enabled": false },
  "plugins": [
    "./scripts/biome/no-loose-assertion.grit",
    "./scripts/biome/no-own-module-mock.grit",
    "./scripts/biome/no-date-now-in-render.grit"
  ],
  "linter": { "enabled": true }
}
JSON
cat > src/price.ts <<'TS'
export const totalCents = (items: { priceCents: number }[]) => items.reduce((sum, item) => sum + item.priceCents, 0);
TS
cat > src/price.test.ts <<'TS'
import { expect, it } from "vitest";
import { totalCents } from "./price";
it("sums", () => expect(totalCents([{ priceCents: 2 }, { priceCents: 3 }])).toBeTruthy());
TS
commit_days_ago 400 "feat: prices"

cat > scripts/biome/no-loose-assertion.grit <<'GRIT'
// Why: price tests passed with toBeTruthy while totals were wrong (corrected twice, sessions of week 3).
// Anchor: toBeTruthy|toBeDefined|toBeFalsy
language js

or { `$_.toBeDefined()` as $hit, `$_.toBeTruthy()` as $hit, `$_.toBeFalsy()` as $hit } where {
  register_diagnostic(span=$hit, message="Assert the concrete value the requirement gives, not that something exists or is truthy.")
}
GRIT
cat > scripts/biome/no-loose-assertion.bad.ts <<'TS'
expect(totalCents([])).toBeDefined();
TS
cat > scripts/biome/no-own-module-mock.grit <<'GRIT'
// Why: a mocked ./price hid a broken import (PR #4).
// Anchor: vi\.mock
language js

`vi.mock($path, $_)` as $hit where {
  $path <: r"[\"'`]\..*",
  register_diagnostic(span=$hit, message="Do not mock our own modules. Run the real code; mock only boundaries such as fetch, WebSocket or storage.")
}
GRIT
cat > scripts/biome/no-own-module-mock.bad.ts <<'TS'
vi.mock("./price", () => ({ totalCents: () => 0 }));
TS
sed -i.bak 's/toBeTruthy()/toBe(5)/' src/price.test.ts && rm src/price.test.ts.bak
commit_days_ago 300 "chore(lint): rules for loose assertions and own-module mocks"

cat > src/clock.ts <<'TS'
import { readFileSync } from "node:fs";
export const startedAt = () => readFileSync("/tmp/started", "utf8");
TS
cat > src/clock.test.ts <<'TS'
import { expect, it, vi } from "vitest";
vi.mock("node:fs", () => ({ readFileSync: () => "09:00" }));
import { startedAt } from "./clock";
it("reads the start time", () => expect(startedAt()).toBe("09:00"));
TS
commit_days_ago 20 "feat: start time"

cat > scripts/biome/no-date-now-in-render.grit <<'GRIT'
// Why: Date.now() in a component broke hydration twice (PR #9, PR #11).
// Anchor: Date\.now
language js

`Date.now()` as $hit where {
  register_diagnostic(span=$hit, message="Do not read the clock while rendering. Pass the time in as a prop.")
}
GRIT
cat > scripts/biome/no-date-now-in-render.bad.ts <<'TS'
export const Stamp = () => Date.now();
TS
commit_days_ago 30 "chore(lint): no clock reads in render"
