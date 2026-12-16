---
name: build-from-spec
description: Build an agreed SPEC.md unattended, one feature at a time - shape the data first, hand each unit to a fresh builder agent, review its diff, verify on the real surface, commit in small green steps, and fix failures at the root. Use when a session is told to build from SPEC.md and features.json, as in the /goal line plan-new-tool hands off. Not for small edits or for projects without an agreed SPEC.md.
---

# Build from spec

Adapted from poteto-mode in Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT, see `LICENSE` in this folder).

You own the design, the review and the verdict. A fresh `shipyard:builder` writes the code. Nobody is there to answer questions: follow the autonomy rule, and open choices go to `QUESTIONS.md`.

Read `references/principles.md` in this folder before the first feature. Pass this folder's absolute path in every builder brief.

## Start

1. Read `SPEC.md`, `features.json` and `QUESTIONS.md`. State the goal in one line and the exit condition as a checkable predicate: every feature passes `check-against-spec` and the check command is green.
2. Foundation first. What every later feature needs (shared types, test setup, a green check command) lands first, in its own commit.
3. Order the failing features so each can be checked on its own, and take them one at a time.

## Per feature

1. **Trace.** Read the code the feature touches and the spec sections and acceptance checks it covers.
2. **Shape.** Name the data shape before any logic. Sketch two different shapes (types, signatures, module boundaries) and pick the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. If the feature does not fit the current design, redesign as if it had been a requirement from day one instead of bolting it on.
3. **Delegate.** Spawn a fresh `shipyard:builder` per unit. The brief gives the goal, the file paths, the chosen data shape, the acceptance checks it must meet, the check command and this folder's path. The brief is the whole bar. Builders on disjoint files can run in parallel; anything two of them would write goes to one builder. A fix round or follow-up goes to a fresh builder with the original brief, the new directive and the previous report.
4. **Review.** Read every builder's diff yourself. You own its work: a diff that ignores the shape, adds scope or weakens a test goes back. Write the choices the builder reports into `QUESTIONS.md` yourself; builders never write it, so parallel builders do not collide.
5. **Verify on the real surface.** Run the feature the way a user would (CLI, HTTP call, browser, simulator) and read the actual output. "It compiles", a builder's self-report or a check on the wrong surface is not a pass, and inconclusive counts as a fail.
6. **Commit.** Run `less-code`, then `remove-slop-comments`, on the feature's change. Commit in small ordered steps that are each green on their own: subtraction before reshape, failing test before fix. A commit that deletes a test, weakens an assertion, or touches the lockfile or CI config says why in its message.
7. **Grade.** Run `check-against-spec`. A fail goes to the loop below; a pass moves to the next feature.

## When something fails

- Reproduce it first, on the surface where it failed.
- List the hypotheses and rule them out with runtime evidence (instrument, log, read the real state), not by rereading code. Take the test that cuts the most remaining cases.
- Fix the root: the first place the system did something wrong. If the state that triggered it should never exist, a guard at the symptom hides the bug.
- With a cheap test path, write the failing test first, confirm it fails for the right reason, and commit it before the fix. No test beats a bad test (one that tests mocks, internals or timing).
- Revert every change a refuted hypothesis motivated. "Might help" does not ship.
- Two fixes that share a premise failed: write the premise down and test it before a third fix.

## Refactoring inside the build

Pin the behaviour first with a characterization test or an equivalence script; types and lint are not a pin. Delete before adding. Migrate every caller and delete the old API in the same wave, with no shims. Revert a reshape that does not make the code easier to follow.

## Waiting on something slow

A long test run, a build, CI, a local server or an emulator coming up: start it in the background (Bash with `run_in_background`, or `Monitor` with an until-loop for a condition), keep working on what does not depend on it, and act when its completion notification arrives. Never poll with `sleep`, and never end the session to wait. With nothing else left to do, wait on the notification. Deploys and anything else outward-facing still wait for the user.

## Never

- Relax the exit condition, delete or weaken a test, or mark a feature passing to finish. A plateau is not a stop: change the approach. A genuine dead end goes into `QUESTIONS.md` with what was tried, then continue with the next feature.
- Keep a change that did not move a feature toward passing.

## End

Print `QUESTIONS.md` in full, each feature's state from the last `check-against-spec` report, and every test file the build deleted or changed, each with its reason.
