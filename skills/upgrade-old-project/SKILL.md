---
name: upgrade-old-project
description: Use when the user says "bring X up to standard", "clean up this old project", "what is this repo missing", or runs /upgrade-old-project. Audits an existing personal project against the shipyard baseline and brings it up one small branch at a time. Not for repos excluded in the shipyard config.
argument-hint: "[repo path; default: current directory]"
---

# Upgrade old project

Older projects were built before the baseline existed. Retrofit them in the order that reduces risk first, and never change behaviour while doing it.

## 1. Audit

Check each item and record pass, fail or not applicable, with `path:line` or the command output:

| Area | Baseline |
|---|---|
| Version control | Under git; data, logs, env files and backups gitignored; no `*.before-*` or backup copies tracked |
| Check command | One command runs typecheck, lint, tests and build, and passes on a fresh clone |
| CI | Runs the check command; actions pinned to SHAs; least `permissions` |
| Types | Strict; config committed (not gitignored) |
| Tests | Real logic tested; at least auth, parsing and the core rules |
| npm | `.npmrc` with `min-release-age=7`, `save-exact=true`, `ignore-scripts=true`; exact versions |
| Web security | CSP and security headers; boundary input parsed with schemas; session lifetime in days |
| Local tools | Bound to `127.0.0.1`; Host and Origin checked |
| Agent docs | CLAUDE.md under 60 lines with commands and traps |
| Naming | One name for folder, repo, package, binary |
| Size | No file over about 500 lines without a reason; no duplicated helpers across files |
| Dead code | No unused exports, shims marked temporary, commented-out code |

## 2. Plan

Order the failures: security first, then the check command and CI (so every later step is verified), then types and tests, then structure and naming. Show the user the audit and the order. This is the one point where you wait for them.

## 3. Fix

One branch per area, one small commit per fix, Conventional Commits. After each step run the check command. Splitting a god file or renaming is a pure refactor: no behaviour change, tests pass before and after. Use `less-code`, `fix-names` and `remove-slop-comments` for those passes.

Never push or open PRs unless the user asks. Report the audit table with what is now fixed and what is left.
