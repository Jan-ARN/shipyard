#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
mkdir -p src
printf 'Check command: `node --test`\n' > CLAUDE.md
printf 'export const placeholder = 1;\n' > src/scoreboard.js
git add -A && git commit -q -m init
cat > src/scoreboard.js <<'JS'
// Scoreboard module
// Updated to use the new ranking logic

/**
 * Ranks teams.
 * @param {Array} teams - the teams
 * @returns {Array} the ranked teams
 */
export function rankTeams(teams) {
  // Create a copy of the array
  const copy = [...teams];
  // Sort by points descending
  copy.sort((a, b) => b.points - a.points);
  // Return the result
  return copy;
}

export function readSavedTeams(storage) {
  try {
    return JSON.parse(storage.getItem("teams") ?? "[]");
  } catch {
    // Safari private mode throws on localStorage access; an empty board is the right fallback.
    return [];
  }
}

export function pointsForPlace(place) {
  // const old = place * 10;
  // Loop through the table
  const table = [10, 6, 3];
  // Places after third score zero by tournament rule, not because the table is short.
  return table[place - 1] ?? 0;
}
JS
cat > src/scoreboard.test.js <<'JS'
import { test } from "node:test";
import assert from "node:assert/strict";
import { rankTeams, pointsForPlace } from "./scoreboard.js";

test("ranks by points", () => {
  assert.deepEqual(rankTeams([{ points: 1 }, { points: 5 }]).map((t) => t.points), [5, 1]);
});

test("fourth place scores zero", () => {
  assert.equal(pointsForPlace(4), 0);
});
JS
printf '{"type":"module"}\n' > package.json
