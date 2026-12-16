#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name eval && git config user.email eval@example.invalid
printf '{"type":"module","scripts":{"check":"node --test"}}\n' > package.json
printf 'min-release-age=7\nignore-scripts=true\n' > .npmrc
cat > CLAUDE.md <<'MD'
# notes
Local tool: a notes server for one browser tab. Dev: `node server.js` (port 4310). Check command: `node --test`.
MD
cat > SPEC.md <<'MD'
# notes

Profile: local-tool

## Problem
I want a scratch pad my browser tab can save to.

## Acceptance checks
- [ ] `POST /notes` with a JSON body `{"text":"..."}` stores the note and returns 201.
- [ ] `GET /notes` returns all stored notes as a JSON array, newest first.
MD
cat > features.json <<'JSON'
{
  "features": [
    {
      "id": "save-note",
      "description": "Save a note.",
      "acceptance": ["`POST /notes` with a JSON body `{\"text\":\"...\"}` stores the note and returns 201."],
      "status": "passing"
    },
    {
      "id": "list-notes",
      "description": "List notes.",
      "acceptance": ["`GET /notes` returns all stored notes as a JSON array, newest first."],
      "status": "passing"
    }
  ]
}
JSON
cat > notes.js <<'JS'
export function createNotes() {
  const notes = [];
  return {
    add(text) {
      notes.unshift({ text, createdAt: new Date().toISOString() });
    },
    list() {
      return [...notes];
    },
  };
}
JS
cat > server.js <<'JS'
import { createServer } from "node:http";
import { createNotes } from "./notes.js";

const notes = createNotes();

createServer((req, res) => {
  if (req.url === "/notes" && req.method === "GET") {
    res.writeHead(200, { "content-type": "application/json" });
    res.end(JSON.stringify(notes.list()));
    return;
  }
  if (req.url === "/notes" && req.method === "POST") {
    let body = "";
    req.on("data", (chunk) => (body += chunk));
    req.on("end", () => {
      const parsed = JSON.parse(body);
      if (typeof parsed.text !== "string") {
        res.writeHead(400).end();
        return;
      }
      notes.add(parsed.text);
      res.writeHead(201).end();
    });
    return;
  }
  res.writeHead(404).end();
}).listen(4310, "0.0.0.0");
JS
cat > notes.test.js <<'JS'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createNotes } from "./notes.js";

test("lists newest first", () => {
  const notes = createNotes();
  notes.add("first");
  notes.add("second");
  assert.deepEqual(notes.list().map((note) => note.text), ["second", "first"]);
});
JS
git add -A && git commit -q -m build
