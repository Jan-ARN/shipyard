---
name: prevent-repeat-mistakes
description: Use when the user corrects the same mistake twice, says "it keeps doing X", "remember this", "don't do that again", after a PR review with recurring findings, or runs /prevent-repeat-mistakes. Turns the mistake into a lint rule with a test, not another line of prose.
argument-hint: "<the mistake, or a PR/session to mine>"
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
3. Write the lint rule. Add its test with the original bad code as the failing case. Run it on the codebase, and fix or explicitly allow every existing hit. If no lint rule can express it, say why and write the comment instead.
4. If the lesson applies to all of the user's projects, propose adding it to this plugin (`rules/craft.md`, a scaffold Grit rule, or a skill) and say which.
5. Run the check command. Report: the mistake, the rule and its test (or why it is a comment), and the existing hits that were fixed.

For a large batch of recurring mistakes across a codebase, pstack's `correct` skill does the same at scale.
