#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
mkdir -p src
printf 'Check command: `node --test`\n' > CLAUDE.md
printf '{"type":"module"}\n' > package.json
cat > src/math.js <<'JS'
export function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}
JS
git add -A && git commit -q -m init
cat > src/rating.js <<'JS'
import { z } from "./schema.js";

function limitToRange(n, lower, upper) {
  if (n < lower) return lower;
  if (n > upper) return upper;
  return n;
}

class RatingFormatterFactory {
  constructor(options = {}) {
    this.options = { locale: "en", showStars: true, ...options };
  }
  create() {
    return (stars) => `${limitToRange(stars, 1, 5)}/5`;
  }
}

export function parseRatingFromRequest(body) {
  if (typeof body !== "object" || body === null) throw new Error("body must be an object");
  if (!Number.isInteger(body.stars)) throw new Error("stars must be an integer");
  return { stars: body.stars };
}

export function formatRating(stars) {
  return new RatingFormatterFactory().create()(stars);
}
JS
cat > src/schema.js <<'JS'
export const z = null;
JS
cat > src/rating.test.js <<'JS'
import { test } from "node:test";
import assert from "node:assert/strict";
import { formatRating, parseRatingFromRequest } from "./rating.js";

test("clamps to five", () => assert.equal(formatRating(9), "5/5"));
test("clamps to one", () => assert.equal(formatRating(0), "1/5"));
test("rejects a string", () => assert.throws(() => parseRatingFromRequest({ stars: "5" })));
JS
