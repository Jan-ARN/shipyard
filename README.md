<img width="100%" src="assets/banner.svg" alt="shipyard: plan hard, build quietly, ship small"/>

<div align="center">

### Plan hard, build quietly, ship small.

A Claude Code plugin for planning and building personal tools

**16 skills · 9 agents · 2 rules · 3 project profiles**

</div>

<br/>

## How a tool gets built

0. **`/brainstorm-ideas`** when there is no idea yet: five small teams hunt the web for real unmet needs and new possibilities, invent standalone products from them, and only the ones that do not exist yet come back as idea cards.
1. **`/plan-new-tool`** takes a rough idea to an agreed `SPEC.md`: `/find-existing-tools`, a first `/idea-council`, `/grill-me`, `/threat-model`, `/fix-names`, then a second council round on the draft spec when the tool stores data, has other users, a network surface or an LLM call.
2. **`/create-project`** sets up git, CI with pinned actions, one check command and a short CLAUDE.md. Lint fails on functions over 60 lines, unawaited promises and catches that drop the error. Profiles: web-app (CSP, Playwright, tests must assert), local-tool (same lint), mac-app (SwiftLint).
3. **`/build-from-spec`** builds in a fresh session under `/goal`: it shapes the data first, hands each unit to a fresh builder agent, reviews the diff and verifies on the real surface. The spec's checks are the finish condition, so Claude Code itself won't let it stop early. It never stops to ask: open choices go to `QUESTIONS.md` with what it picked and why.
4. **`/check-against-spec`** has a separate agent grade the result against the spec and the security baseline. It drives the app in a browser or simulator and brings screenshots as evidence. **`/less-code`** and **`/remove-slop-comments`** trim each finished feature before it is committed.
5. **`/review-before-merge`** has blind agents try to break the branch before a human sees the PR. Every finding is proven by a run, and only then is the PR text checked against the diff.
6. **`/prevent-repeat-mistakes`** turns a mistake corrected twice into a lint rule with a test that fails on the original code. With `prune` it proposes deleting rules nobody needs anymore.

**`/upgrade-old-project`** brings an older repo up to the same baseline, starting with **`/mine-fixes`**, which turns the repo's past fix commits into patterns, guards and a list of hotspots.

Every council member and the council's judge are Claude, and models tend to favour their own model family. The council lowers the pull toward agreeing with you; it does not remove it.

## Always on

Hooks load `rules/` into every session and into code-writing subagents: write less code, name things clearly, ask while planning but never while building. When Claude commits code, a hook reminds it to run `/less-code` and `/remove-slop-comments` if they have not run on that change yet. The security baseline is not always on: it lives where it acts, in `/threat-model`, the project profiles and the spec checker. In repos excluded in the config no rules load (they do load if the config cannot be read), and `/plan-new-tool`, `/create-project`, `/upgrade-old-project` and `/build-from-spec` are blocked when Claude calls them (a slash command you type yourself still runs). Every other skill still works there, including `/review-before-merge` and `/mine-fixes`, which read and report by default. Block more with `EXCLUDE_SKILL`.

## Install

Needs Claude Code, `git`, and Python 3.9 or newer at `/usr/bin/python3` for the hooks (macOS ships it with the Xcode command line tools).

```
/plugin marketplace add Jan-ARN/shipyard
/plugin install shipyard@shipyard
```

Update with `/plugin marketplace update shipyard`, then `/plugin update shipyard@shipyard`, then `/reload-plugins`. Remove it with `/plugin uninstall shipyard@shipyard` and `/plugin marketplace remove shipyard`; the config file, if you made one, stays until you delete it.

## Config

The config file is optional. Without it, shipyard runs in every repo, new projects go in the parent of the current directory, and the idea scout and `/create-project` skip the work and reference-project steps.

It lives at `${XDG_CONFIG_HOME:-~/.config}/shipyard/config`, outside any repo. Each line is `KEY=value`. Lines starting with `#` and lines without `=` are ignored, and spaces around the key and value are trimmed. Write comments on their own line: a `#` after a value becomes part of the value.

| Key | What it does | Default |
|---|---|---|
| `EXCLUDE_ORIGIN` | A Python regex, matched case-insensitively against every remote of the repo, and of a local checkout it was cloned from. A config or pattern that cannot be read counts as a match. In a matching repo, no rules load and `/plan-new-tool`, `/create-project`, `/upgrade-old-project` and `/build-from-spec` are blocked. The idea scout in `/brainstorm-ideas` also skips matching repos. Use it for work repos. Repeat the line for more patterns. | No repo is excluded |
| `EXCLUDE_SKILL` | A skill name, without the `shipyard:` prefix, that is also blocked in excluded repos. Repeat the line for more skills. | Only the four project skills are blocked |
| `PROJECTS_DIR` | Folder where `/plan-new-tool` and `/create-project` create new projects, and where the idea scout looks for your existing ones. | The parent of the current directory |
| `WORK_GH_OWNER` | GitHub owner whose PRs by you the idea scout skims (titles only) for themes. | Not searched |
| `WORK_ISSUES_REPO` | `owner/repo` whose issues assigned to you the idea scout skims (titles only). | Not searched |
| `REFERENCE_WEB_APP`, `REFERENCE_LOCAL_TOOL`, `REFERENCE_MAC_APP` | An existing project that `/create-project` reads for patterns when it scaffolds that profile. | No reference project |

```
# Keep shipyard out of my employer's repos
EXCLUDE_ORIGIN=github\.com[:/]acme-corp/
# Keep mine-fixes out of them too
EXCLUDE_SKILL=mine-fixes
PROJECTS_DIR=~/code
WORK_GH_OWNER=acme-corp
REFERENCE_WEB_APP=~/code/recipe-box
```

## Layout

- `skills/`: one folder per skill
- `agents/`: council member, spec checker, less-code reviewer, builder, breaker, fix clusterer, idea scout, maker and shaper
- `hooks/`: rule loader, commit reminder and the excluded-repo guard
- `rules/`, `templates/`: always-on rules (craft, autonomy); SPEC, ADR, CLAUDE.md, features.json, QUESTIONS
- `evals/`: one case per behaviour that must not regress. `evals/run.sh --tag fast` after changing a skill, `evals/run.sh` for the whole suite including the web and council cases. After a model change, run the fast suite too, with `--model <id>`. `--without skills/<name>` (or a rule, agent or hook path) runs it without that part

## Credits

Turning a repeated correction into a lint rule, and parts of the overall approach, are inspired by Lauren Tan's (poteto) [pstack](https://github.com/cursor/plugins/tree/main/pstack). `/build-from-spec` and its principles are adapted from pstack's poteto-mode under its MIT license (`skills/build-from-spec/LICENSE`).

<img width="100%" src="assets/footer.svg" alt="The slipway is empty. The ship is afloat."/>
