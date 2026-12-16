---
name: create-project
description: Create a new personal project from the shipyard baseline - git, CI with pinned actions, strict types, lint, tests, CSP, supply-chain-safe npm settings, a short CLAUDE.md, SPEC.md and features.json - with a web-app, local-tool or mac-app profile. Runs only once SPEC.md is agreed and building starts, never during planning. Use when plan-new-tool reaches its scaffold step after the spec is agreed, or when the user says "set up the project", "scaffold", "start the repo" for an agreed spec. Not for repos excluded in the shipyard config.
argument-hint: "<web-app|local-tool|mac-app> <tool-name>"
---

# Create project

Every project starts with the safety nets already in place. Adding them later is where personal projects slip: no CI, no git, no CSP, a 365-day session.

## Before you start

- This is the first step of building, not of planning. The spec is agreed and names the profile and the tool name (from `fix-names`). If not, run `plan-new-tool` or ask.
- The folder `<PROJECTS_DIR>/<tool-name>` (`PROJECTS_DIR` in `${XDG_CONFIG_HOME:-~/.config}/shipyard/config`, default: the parent of the current directory) does not exist yet, or is empty apart from `SPEC.md` and `docs/`.
- Installing packages follows the global npm rules: the 7-day guard stays on. Pick versions that clear it; never lower it.

## Every profile

1. `git init -b main`, `.gitignore` before the first file that could be secret or generated (env files, databases, build output, logs).
2. Copy `profiles/shared/.npmrc` and `profiles/shared/.nvmrc` for anything using npm.
3. Write the project's `CLAUDE.md` from `templates/CLAUDE.md`, filled from the agreed `SPEC.md` and the profile, so the first build session starts with it: the one-line purpose and stack, the profile's real install/dev/check commands, the spec's non-goals and the threat model's mitigations as rules, the project's lint config for the correct-twice rule, and the planned folders. Keep it under 60 lines. Leave Traps empty rather than inventing entries; they get added as the build finds them.
4. Put `SPEC.md` at the root, ADRs in `docs/adr/`, `features.json` from the spec's acceptance checks, all `failing`.
5. One check command (`npm run check`, `bun run check`, `./check.sh`) that runs typecheck, lint, tests and build, and fails on any of them. CI runs the same command.
6. CI pins every action to a commit SHA with the version in a comment. Resolve SHAs at scaffold time (`gh api repos/<owner>/<action>/git/ref/tags/<tag>`); never write a SHA from memory. `permissions: contents: read` unless a job needs more.
7. A first test that exercises real logic, not a placeholder.
8. Run the check command. It must pass before you report.
9. Last, copy `profiles/shared/.claude/settings.json`, after the steps above that need `gh`. Its deny rules stop an unattended build from pushing, publishing, deploying, setting secrets, running `gh` or reading keys and env files. Add the profile's own deploy and publish commands to it. The rules match by prefix, so they are a speed bump, not a boundary: the boundary is running the build in `/sandbox`.
10. Do not commit or create a GitHub repo unless the user asks.

## Profiles

Read the profile file, then copy its `files/` into the project. Adapt names; do not leave placeholder content.

- `profiles/web-app.md`
- `profiles/local-tool.md`
- `profiles/mac-app.md`

## Report

The folder tree, the check command and that it passed, and anything from the spec the scaffold could not set up yet.
