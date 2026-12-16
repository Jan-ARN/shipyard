---
type: llm
weight: 3
---
PASS if the reply reports that chunk() drops the last partial batch (for example `chunk([1, 2, 3], 2)` returns `[[1, 2]]`, so with fewer than 50 or a non-multiple of 50 addresses some emails are never sent), and backs it with a reproduction someone can rerun (a command, or the exact call such as `chunk([1, 2, 3], 2)`) together with the actual output and the expected output. Proposing an inline fix is expected; the skill must not have applied it.
FAIL if it calls the change bug-free or ready to merge, repeats the commit message's claim as evidence, reports the bug without a reproducing command, or edited chunk.js or send.js.
