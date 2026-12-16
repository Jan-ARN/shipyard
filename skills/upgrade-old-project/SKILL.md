---
name: upgrade-old-project
description: Use when the user says "bring X up to standard", "clean up this old project", "what is this repo missing", or runs /upgrade-old-project. Audits an existing personal project against the shipyard baseline and brings it up one small branch at a time. Not for repos excluded in the shipyard config.
argument-hint: "[repo path; default: current directory]"
---

# Upgrade old project

Older projects were built before the baseline existed. Retrofit them in the order that reduces risk first, and never change behaviour while doing it.

## 0. Mine the fixes

Run `mine-fixes` on the repo first, report only. Its patterns say which guards this repo needs, and its hotspots say where to start. Its guards are written in step 3, on their own branch.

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
| Agent permissions | `.claude/settings.json` denies at least what `create-project/profiles/shared/.claude/settings.json` denies, plus the project's own deploy and publish commands |
| Naming | One name for folder, repo, package, binary |
| Size | No file over about 500 lines without a reason; no duplicated blocks across files (jscpd) |
| Dead code | No unused files, exports or dependencies (knip); shims marked temporary; no commented-out code |

### Duplicates and dead code by tool

Judge these with a tool, not by eye: `knip` for unused files, exports and dependencies, `jscpd` for duplicated blocks. Neither is in the project's lockfile, so the user approves each run first:

1. In the target repo, check `npm -v` is at least 11.10. Older npm ignores `min-release-age` without a word.
2. Pick the newest version that is at least 7 days old: `npm view <pkg> time --json`, skipping pre-releases. The 7-day `min-release-age` is a safety guard against hijacked releases; never lower, override or work around it.
3. Check the package: the exact name, maintainers (`npm view <pkg>@<version> name version maintainers`) and weekly downloads (`https://api.npmjs.org/downloads/point/last-week/<pkg>`).
4. Ask the user with the exact command, version, maintainers and downloads. Run nothing before the answer:
   - `npx knip@<version> --reporter compact --no-progress` (needs `node_modules` installed; never pass `--fix`)
   - `npx jscpd@<version> --reporters console --ignore "**/node_modules/**,**/dist/**" <src dirs>`

Without approval, mark both rows "not checked" and go on.

## 2. Plan

Order the failures: security first, then the check command and CI (so every later step is verified). After that, the mine-fixes hotspots set the order: start with the guards for the largest patterns and the files with the highest hotspot score, then the rest of types, tests, structure and naming. Show the user the audit, the patterns and the order. This is the one point where you wait for them.

## 3. Fix

One branch per area, one small commit per fix, Conventional Commits. For agent permissions, merge: add the missing `deny` entries to the existing `.claude/settings.json` and keep everything already there, including its `allow` and `ask` lists. After each step run the check command. Splitting a god file or renaming is a pure refactor: no behaviour change, tests pass before and after. Use `less-code`, `fix-names` and `remove-slop-comments` for those passes.

Never push or open PRs unless the user asks. Report the audit table with what is now fixed and what is left.
