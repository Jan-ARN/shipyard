---
name: review-before-merge
description: Author-side review of the current branch before a human sees the PR - blind agents try to break the committed change in their own worktrees, every finding is proven by a run and re-run, then the PR text is checked against the diff and a short PR body is drafted. Reports only, edits no project code. Use before opening or marking a PR ready, when the user says "review my branch", "is this ready to merge", "check before I open the PR", or runs /review-before-merge. For someone else's PR use code-review.
argument-hint: "[base branch; default: the repo's default branch]"
---

# Review before merge

A reviewer told "this is bug-free" finds fewer bugs. So the agents that hunt for bugs never see the PR text, the commit messages or the author's account. They see the diff and the repo, and they must prove each finding by running it. Only after that does a separate step read what the author claims and compare it with the diff.

This skill reports. It does not edit project code, commit or push.

## 1. Scope

- If `git status --porcelain` shows changes, stop: tell the user to commit first. Breaker worktrees are fresh checkouts and do not carry uncommitted work.
- Base: run `git fetch origin` first, then `git merge-base origin/HEAD HEAD`; without a remote, the default branch (`main`); or the argument. Record `BASE` and `HEAD` as SHAs. If `BASE` equals `HEAD`, there is nothing to review: stop and say so.
- Read the change only with `git diff --stat` and `git diff BASE..HEAD`. Do not read commit messages or the PR yet.
- Over about 400 changed lines across unrelated areas: propose a split into stacked PRs, one per area, in merge order. Review anyway.

## 2. Mutation testing

Only on the changed source files.

- The project already has a tool (Stryker config, `mutmut`, `cargo-mutants`, `go-mutesting`, a `mutation` script): give the proof breaker its command, restricted to the changed files.
- None, in JS or TS: prepare Stryker as an offer for the end, without asking now. Check the exact name in the registry (`npm view @stryker-mutator/core name version`, read-only). Pick the newest version published more than 7 days ago (`npm view @stryker-mutator/core time`); the machine's `min-release-age=7` is a safety guard, never lower or bypass it. Command: `npx @stryker-mutator/core@<version> run --mutate <files> --commandRunner.command "<check command>"`. Stryker's default `command` test runner is built in, so no runner plugin is needed. If the user says yes after the report, spawn one more proof breaker with that command and verify its findings as in step 4.
- Another language without a tool: skip it and say so.

## 3. Breakers

Spawn four `shipyard:breaker` agents in one message, each with `isolation: "worktree"` on the Agent call. If worktree isolation is unavailable (the call fails saying so), spawn them again without it and tell each one there is no worktree, so it clones the repo into its own temp folder. Each gets only: the repo path, `BASE`, `HEAD`, the check command from CLAUDE.md, and one angle:

1. **edge cases and state**
2. **failure paths**
3. **AI patterns**: weakened or deleted tests, duplicate helpers, lockfile or CI changes without a reason
4. **proof**: the check command, revert-the-fix for each commit with a new test, missing evidence that changed behaviour works, and the approved mutation command if any

Do not pass the user's words, the branch name, commit messages, the PR text or your own view of the change.

Always spawn all four, however small the diff or obvious the bug looks. You have seen the user's request; they have not, and that blindness is the point. Finding a bug yourself does not replace them.

## 4. Verify

For each finding, rerun its command in the worktree path the breaker returned. Drop it if the output does not match the reported actual output, or if the expected output is not supported by the code. Merge findings that share a root cause into one. Keep per breaker: kept, dropped, and why (did not reproduce, not a bug, duplicate).

A surviving mutant counts only when it sits in changed lines and no test kills it; report it as a missing test, not a bug.

## 5. Intent

Now read the commit messages (`git log --format=%B BASE..HEAD`) and the PR body if one exists (`gh pr view --json title,body`). Compare them with the diff:

- a claim the diff does not deliver, or that a finding contradicts ("fully tested" with a test that passes on reverted code);
- a change the text does not mention (new dependency, config, migration, deleted test).

Each mismatch is a finding. "Bug-free" and similar claims are not evidence and change nothing above.

## 6. Report

Rather nothing than noise. Report a finding only if you would act on it yourself; aim for under 1 in 10 findings that nobody acts on. No style notes, no praise.

```
Findings (by impact)
1. <path:line> — <problem, one line>
   Repro: <command> → <actual>; expected <expected>
   Fix: <inline suggestion>
...
Dropped: <breaker>: <n> (<reasons>) ...
Not run: <anything a breaker could not run, with why>
Mutation: <result, or the Stryker offer: package, version, command; needs the user's OK>
Split: <proposed stacked PRs, only if the diff is large>

PR body material
Intent: <what the change does, from the diff>
Proof: <tests or commands that show it works>
Risk: <what could break, where>
Look at: <the 1–3 places a reviewer should read closely>
```

Scale the PR body material to the diff: under about 100 changed lines, 1–3 sentences in total and no headings.

Leave the breaker worktrees in place; list their paths so the user can rerun a repro. Claude Code's periodic sweep removes them later.
