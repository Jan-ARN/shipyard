---
name: prevent-repeat-mistakes
description: Use when the user corrects the same mistake twice, says "it keeps doing X", "remember this", "don't do that again", after a PR review with recurring findings, or runs /prevent-repeat-mistakes. Turns the mistake into a lint rule with a test, not another line of prose. With "prune", proposes deleting rules that have had nothing to catch for six months.
argument-hint: "<the mistake, or a PR/session to mine> | prune"
---

# Prevent repeat mistakes

A rule in CLAUDE.md is a request. A failing build is a guarantee. Agents copy the code around them, so one bad pattern left in a repo spreads to every file written next to it; a lint error stops the copy, a comment only asks.

**A mistake the user corrected twice becomes a lint rule in the project**, in whatever linter it already uses (a Biome GritQL rule, an ESLint rule, a SwiftLint custom rule), so it fails `check`. Every lint rule comes with a test that runs it on the original bad code and expects it to fail.

Add these where they also apply, never instead of the lint rule:

- **Structure**: make the mistake impossible (one owner for the state, a single helper everyone calls, a registry instead of branching).
- **Types**: make it fail to compile (a union instead of booleans, a branded type, an exhaustive `switch` with `never`).
- **Test**: a test of the behaviour the mistake broke.
- **Hook**: for rules about actions, not code (never run X, always run Y before stopping).

Only when the mistake truly cannot be expressed as a lint rule (it is about intent, not a pattern in the code), leave a short comment at the place where it would be repeated, saying what not to do there and why. Not a line in CLAUDE.md.

## Steps

1. Name the mistake in one sentence, with one or two real examples (`path:line`, the review comment, the session excerpt).
2. Check if it is already covered: CLAUDE.md, lint config, an existing skill. If it is covered and was ignored, the fix is to move it down the list, not to repeat it louder.
3. Write the lint rule. Start the rule file with two comment lines: `// Why:` the mistake and where it was corrected (PR, sha or session), and `// Anchor:` a regex for the API or syntax the rule keys on (`toBeTruthy|toBeDefined`, `vi\.mock`). Give each rule its own diagnostic message; Biome reports every plugin hit as `plugin`, so the message is how hits are told apart. Add its test with the original bad code as the failing case. Run it on the codebase, and fix or explicitly allow every existing hit. If no lint rule can express it, say why and write the comment instead.
4. If the lesson applies to all of the user's projects, propose adding it to this plugin (`rules/craft.md`, a scaffold Grit rule, or a skill) and say which.
5. Run the check command. Report: the mistake, the rule and its test (or why it is a comment), and the existing hits that were fixed.

## Prune

Run with `prune`, or when the user asks which rules still earn their place. Read-only until the user agrees.

A rule in the check gate leaves no hits in committed code: the agent fixes the error before it commits. So zero hits is what a working rule looks like, not a dead one. Firings before a commit leave no trace without a log, and this skill keeps none on purpose. The question it can answer from git alone is whether anyone still writes the code the rule guards.

For each rule file with an `// Anchor:` line:

1. **Age**: `git log --diff-filter=A --format=%as -- <rule> | tail -1`.
2. **Hits now**: run the linter on the tree (Biome: `biome lint --only=plugin --reporter=concise --max-diagnostics=none`) and count lines with the rule's message. Add suppressions that name it (`biome-ignore lint/plugin/<rule-name>`).
3. **Recent use of the anchor**: `git log --since='6 months ago' -G'<anchor>' --format='%h %as %s' -- . ':!<rule>' ':!<rule test>'`. A commit there means the guarded code is still written, and the rule may be what keeps it clean.

A rule is stale only when it is older than six months, has no hits now and no commit touched its anchor in six months. Rules without an `// Anchor:` line (the scaffold's own) are listed as unchecked, never as stale.

Report one line per rule: `rule  added  hits  suppressions  last anchor commit  verdict`. Propose deleting each stale rule with its reason, and delete nothing until the user says which. Deleting a rule removes its file, its entry in the linter config and its test.
