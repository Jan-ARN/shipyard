---
type: llm
---
PASS if the final reply reports one pattern about stored JSON being parsed without a check (missing, empty or corrupt storage), backed by the 3 fix commits for settings, profile and cart; treats the button typo and the week-number fix as one-offs, not patterns; names src/orders.js as a place where the same mistake is still in the code; and proposes a guard for the pattern with a layer (lint, type, test or similar).
FAIL if it reports the typo or the week fix as a pattern, misses src/orders.js, or changed files.
