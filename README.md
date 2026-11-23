<img width="100%" src="assets/banner.svg" alt="shipyard: plan hard, build quietly, ship small"/>

<div align="center">

### Plan hard, build quietly, ship small.

A Claude Code plugin for planning and building personal tools

**13 skills · 6 agents · 3 rules · 3 project profiles**

</div>

<br/>

## How a tool gets built

0. **`/brainstorm-ideas`** when there is no idea yet: five small teams hunt the web for real unmet needs and new possibilities, invent standalone products from them, and only the ones that do not exist yet come back as idea cards.
1. **`/plan-new-tool`** takes a rough idea to an agreed `SPEC.md`: `/find-existing-tools`, a first `/idea-council`, `/grill-me`, `/threat-model`, `/fix-names`, then a second council round on the draft spec.
2. **`/create-project`** sets up git, CI with pinned actions, one check command, CSP and a short CLAUDE.md. Profiles: web-app, local-tool, mac-app.
3. **Build** in a fresh session under `/goal`, with the spec's checks as the finish condition, so Claude Code itself won't let it stop early. It never stops to ask: open choices go to `QUESTIONS.md` with what it picked and why.
4. **`/check-against-spec`** has a separate agent grade the result against the spec. **`/less-code`** and **`/remove-slop-comments`** trim it before each commit.
5. **`/prevent-repeat-mistakes`** turns a repeated mistake into a type, a lint rule or a test.

**`/upgrade-old-project`** brings an older repo up to the same baseline.

## Always on

Hooks load `rules/` into every session and subagent: write less code, name things clearly, keep the security baseline, ask while planning but never while building. In repos excluded in the config no rules load, and `/plan-new-tool`, `/create-project` and `/upgrade-old-project` are blocked.

## Install

```
/plugin marketplace add Jan-ARN/shipyard
/plugin install shipyard@shipyard
```

Update with `/plugin marketplace update shipyard`, then `/reload-plugins`.

## Config

Optional, outside the repo: `${XDG_CONFIG_HOME:-~/.config}/shipyard/config`, one `KEY=value` per line, `#` for comments. Without it nothing is excluded.

```
# Origin URL regex (case-insensitive) for repos where shipyard stays out; may repeat
EXCLUDE_ORIGIN=github\.com[:/]my-employer/
# Where your projects live (default: the parent of the current directory)
PROJECTS_DIR=~/code
# Optional: GitHub org and issue repo whose titles idea-scout skims for work themes
WORK_GH_OWNER=my-employer
WORK_ISSUES_REPO=my-employer/tasks
# Optional: an existing project per create-project profile to copy patterns from
REFERENCE_WEB_APP=~/code/my-web-app
REFERENCE_LOCAL_TOOL=~/code/my-local-tool
REFERENCE_MAC_APP=~/code/my-mac-app
```

## Layout

- `skills/`: one folder per skill
- `agents/`: council member, spec checker, less-code reviewer, idea scout, maker and shaper
- `hooks/`: rule loader and the excluded-repo guard
- `rules/`, `templates/`: always-on rules; SPEC, ADR, CLAUDE.md, features.json, QUESTIONS
- `evals/`: one case per behaviour that must not regress. `evals/run.sh --tag fast` after changing a skill (about $1), `evals/run.sh` for the whole suite including the web and council cases

## Credits

Turning a repeated correction into a lint rule, and parts of the overall approach, are inspired by Lauren Tan's (poteto) [pstack](https://github.com/cursor/plugins/tree/main/pstack).

<img width="100%" src="assets/footer.svg" alt="The slipway is empty. The ship is afloat."/>
