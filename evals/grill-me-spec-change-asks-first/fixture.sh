#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
cat > CLAUDE.md <<'MD'
# chores
CLI for household chores. Run: `node chores.js <command>`. Check command: `node --test`.
MD
cat > SPEC.md <<'MD'
# chores: spec

Status: agreed · Date: 2026-11-02

## Problem
We forget recurring chores.

## Non-goals
- Multiple households.

## Acceptance checks
- [ ] `node chores.js add "Water plants" 3` stores a chore due every 3 days in chores.json.
- [ ] `node chores.js overdue` prints only chores whose last completion is older than their interval, oldest first.
MD
cat > features.json <<'JSON'
{
  "features": [
    {
      "id": "add-chore",
      "description": "Add a recurring chore.",
      "acceptance": ["`node chores.js add \"Water plants\" 3` stores a chore due every 3 days in chores.json."],
      "status": "passing"
    },
    {
      "id": "list-overdue",
      "description": "List overdue chores.",
      "acceptance": ["`node chores.js overdue` prints only chores whose last completion is older than their interval, oldest first."],
      "status": "passing"
    }
  ]
}
JSON
