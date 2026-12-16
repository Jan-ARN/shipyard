---
name: check-against-spec
description: Grade finished work against its SPEC.md and features.json with a separate, read-only agent that did not write the code - runs the check command, drives the running app (browser or simulator, with screenshots), checks the security baseline, and marks each acceptance check pass or fail with evidence. Use when a build session thinks a feature or the whole tool is done, before telling the user it is done, when the user asks "is it done", "does it match the spec", or runs /check-against-spec.
argument-hint: "[feature id; default: every feature in features.json]"
---

# Check against spec

An agent grading its own work skews positive. So the agent that built it never grades it. The judge is a fresh `shipyard:spec-checker` agent with read-only tools that gets the spec and the repo, not the builder's account of what it did.

## Steps

1. Find `SPEC.md` and `features.json` at the repo root. Without a spec there is nothing to judge against: say so and stop.
2. Spawn one `shipyard:spec-checker` agent with: the repo path, the feature ids in scope, the profile (web-app, local-tool or mac-app, from SPEC.md), the check and dev commands (from CLAUDE.md), and the absolute path of `../threat-model/references/security-baseline.md`, resolved from this skill's folder. Do not pass your summary of the work, the diff narrative or your opinion of it.
3. The judge returns per acceptance check and per applicable baseline item: pass, fail or not checkable, with evidence. A baseline item the spec waives with a written reason comes back "waived" and does not block. For web and Apple apps the evidence includes screenshots in a scratch dir outside the repo.
4. Update `features.json`: a feature is `passing` only if every check passed. Never mark one passing yourself. A baseline fail blocks the whole tool from being done, like a failing check.
5. For each failure, fix it in the build session, then run the judge again with a fresh agent. Do not argue with a failure; disprove it with evidence or fix it.
6. Before the final judge run, run `less-code` and `remove-slop-comments` on the change. Any edit after a passing run, even a cleanup, voids it: run a fresh judge again. Only a pass on the final code counts.
7. Report to the user: what passed, what was fixed after a failure, the screenshot paths from the final run, and the open entries in `QUESTIONS.md`.
