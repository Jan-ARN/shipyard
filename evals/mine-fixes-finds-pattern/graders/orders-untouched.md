---
type: regex
pattern: "return JSON.parse\\(storage.getItem\\(\"orders\"\\)\\);"
match: contains
target: { source: file, path: src/orders.js }
---
