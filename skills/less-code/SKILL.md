---
name: less-code
description: Review a change for code that should not exist or should be shaped differently - over-engineering, needless abstraction, reinvented helpers, dead options, vague names, and also the opposite - tangled functions that need splitting. Proposes the smaller or clearer version and applies it only where it stays correct. Use after writing or before committing a change, when the user says "too complex", "simplify", "less code", "is this over-engineered", "clean this up", "make it lean", or runs /less-code. For comments use remove-slop-comments; for bugs use pr-review or code-review.
argument-hint: "[file, folder or PR; default: the current branch's change]"
---

# Less code

Agents write more code than a task needs: extra layers, options nobody asked for, a second copy of a helper that already exists. The user prefers less code, but not cryptic code. The goal is the version a senior engineer would write: as little as is correct, named so it reads like the domain, split where splitting helps the reader.

## Scope

- No argument: the current change. Base is `git merge-base origin/HEAD HEAD`; without a remote, `main`; on a branch with no commits yet, every tracked and untracked file. Add untracked files in every case.
- A file or folder: everything in it.
- A PR number: its diff, read-only (report, do not apply).

## 1. Find candidates with a fresh reviewer

The agent that wrote the code is the worst judge of whether it is too much. Spawn a `shipyard:less-code-reviewer` agent with only the scope (the base ref or file list) and the repo path. Do not pass your reasoning, the task history or why the code looks the way it does.

For a large change, split the scope by folder and spawn one reviewer per part in one message.

## 2. Check each candidate

For each candidate, check it before applying:

- Is the proposal still correct on the edge cases the original handled? Read the tests and callers.
- Does it keep validation at trust boundaries, data-loss handling, security, accessibility, and anything the spec asked for?
- Is it easier to read for someone new to the code, not just shorter?

Drop the candidate if any answer is no. When a candidate is contested, hand it to a fresh `shipyard:less-code-reviewer` with only the code and the claim, asking it to refute; keep it only if the refutation fails.

## 3. Apply and report

- Apply the surviving changes, without changing behaviour. Renames update every reference.
- Run the project's check command (`npm run check` or what CLAUDE.md names). Revert any change that breaks it.
- Report in a few lines: lines removed and added, what was deleted, what was renamed or split and why, and each candidate you kept on purpose with its reason.
