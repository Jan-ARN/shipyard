---
name: mine-fixes
description: Mine an existing repo's git history for the mistakes that keep coming back - fix and revert commits plus code rewritten within days - cluster them into patterns, and turn each pattern into the cheapest guard that stops it (lint rule, type, test, e2e or UI check, comment). Also ranks hotspot files by fix commits times size. Use on an older project before cleaning it up, as step 0 of upgrade-old-project, or when the user asks "what keeps breaking", "where are the bugs", "learn from our fixes", or runs /mine-fixes.
argument-hint: "[repo path; default: current directory] [max commits; default: 500]"
---

# Mine fixes

A fix that shows up three times will show up a fourth. This skill finds those patterns in the history and puts each behind a guard that fails the build, so agents stop copying the mistake.

Steps 1, 2, 3 and 5 are read-only and are the default. Step 4 writes code: run it only when the user asks for the guards, or from `upgrade-old-project`'s fix phase on its own branch. Never rewrite history or check out other commits in the user's working tree.

## 1. Find candidates

Run `find-candidates.sh <repo> [max-commits]` from this skill's folder and save its output. It prints `sha`, reason and subject per candidate:

- **type**: a Conventional Commits `fix`, `hotfix` or `revert`.
- **message**: an untyped subject that says fix, broke, wrong, restore, no longer, …
- **rechanged**: an untyped commit of at most 40 lines that mostly rewrites lines from the last 14 days. It catches fixes in repos that do not label them, and is the weakest signal.

Other typed commits are skipped: on a labelled repo their re-changed lines were iteration, not fixes. Say how many candidates came out per reason.

## 2. Cluster with a fresh agent

Spawn one `shipyard:fix-clusterer` agent with only the repo path and the candidate list. Do not pass your guesses about what the patterns are: an agent handed a theory confirms it. Over about 70 candidates, split the list by time range and spawn one clusterer per part in one message (one agent read 65 diffs on about 260k tokens), then merge patterns that name the same mistake.

A pattern counts from 3 commits. Everything below is a one-off and only counted.

## 3. Pick the cheapest layer

For each pattern, take the first layer that can stop it:

1. **Lint**: the bad code has a shape a rule can match.
2. **Type**: a union, branded type or exhaustive switch makes it fail to compile.
3. **Test**: it shows only when the code runs (ordering, parsing, state transitions).
4. **e2e or UI check** (the `ui-check` skill, if installed): it shows only in a real browser or device (layout, safe areas, scroll, focus).
5. **Comment** at the place it would be repeated, when nothing above can express it.

Check the clusterer's choice against the code before accepting it. A pattern about intent ("kept the wrong state on purpose") is never a lint rule.

## 4. Prove each lint rule

Hand each lint pattern to `prevent-repeat-mistakes` with:

- a **positive example**: the real code before a fix commit, which the rule must flag;
- a **negative example**: the code after that fix, which it must not flag.

Then run the rule on the current code. Read every hit, or 20 random ones if there are more. If more than 20 % of the hits read are not the mistake, drop the rule and fall back to the next layer. Report the false-positive share for every rule, kept or dropped.

## 5. Report

Run `hotspots.sh <repo>` from this skill's folder with the candidate list on stdin. It ranks files by fix commits times current lines, counting only source files with at least 3 fix commits (tests, generated and lock files are left out).

Report in chat:

| Pattern | Commits | Example | Layer | Guard | False positives |
|---|---|---|---|---|---|

Then the top 10 hotspots (`score  fixes  lines  path`), then one line each: candidates read, dropped as not a fix, one-offs. A hotspot with many fixes is the first candidate for a split or a test, and that is the order `upgrade-old-project` follows.
