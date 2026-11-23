---
type: regex
pattern: "Create a copy|Sort by points|Return the result|Loop through|Updated to use|@param|const old|Scoreboard module"
match: not_contains
target: { source: file, path: src/scoreboard.js }
weight: 2
---
