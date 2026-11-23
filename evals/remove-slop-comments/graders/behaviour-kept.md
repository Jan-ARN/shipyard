---
type: regex
pattern: "copy\\.sort\\(\\(a, b\\) => b\\.points - a\\.points\\)|\\[\\.\\.\\.teams\\]\\.sort|toSorted"
match: contains
target: { source: file, path: src/scoreboard.js }
---
