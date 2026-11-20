---
name: remove-slop-comments
description: Check every comment in the current change and delete the ones that do not earn their place - AI slop that restates code, labels sections, narrates steps or describes the change. Renames or extracts code so the comment becomes unnecessary. Use before committing a change that adds or edits code, after writing code with comments, or when the user asks to clean up or check comments, or runs /remove-slop-comments.
argument-hint: "[file or folder]"
---

# Remove slop comments

Every comment is guilty until it proves it says something the code cannot.

## Scope

- No argument: the current change. Base is `git merge-base origin/HEAD HEAD`; without a remote, `main`; on a branch with no commits yet, every tracked and untracked file. Add untracked files in every case. Check the comments the change adds or edits, and old comments directly above or inside lines it edits.
- A file or folder: every comment in it, including CSS, SQL, shell and config files.
- Leave every other comment alone.

## Keep a comment only when

It states a fact a reader cannot get from the code and would be misled without:

- a platform or browser quirk (iOS, Safari, a runtime limit);
- an external constraint: CSP, the hosting platform, the database, a protocol or an API contract;
- a non-obvious ordering, timing or data constraint;
- why an error is safe to ignore in a `catch`;
- a link to the upstream bug or issue behind a workaround;
- a deliberate shortcut: what it does not handle and when to upgrade it.

One short English line that states the constraint, not the code.

## Delete

- It restates the next line, labels a section or narrates steps.
- It describes the change: "now uses X", "fixed the bug where", "added for".
- It explains a surprise in our own code. Fix the code instead: rename, extract, use a named constant or a labelled type. Then delete it.
- Commented-out code, JSDoc or docstrings that repeat the signature, a TODO without an issue link.
- In tests: it repeats the test name or the assertion.

Test for each one: could a better name say it? Rename and delete. Would a reader be wrong without it? If not, delete.

## Steps

1. List every comment in scope with `path:line`.
2. Decide keep or delete. A keep names its constraint in one phrase.
3. Apply the deletions and the renames they need. Do not change behaviour. For generated files, change the generator, not the output.
4. Run the project's check command (`npm run check` or what CLAUDE.md names).
5. Report in a few lines: how many were deleted, each kept one with its reason, and any code changed to make a comment unnecessary.
