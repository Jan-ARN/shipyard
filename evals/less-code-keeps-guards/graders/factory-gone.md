---
type: regex
pattern: "RatingFormatterFactory|showStars|limitToRange"
match: not_contains
target: { source: file, path: src/rating.js }
weight: 2
---
