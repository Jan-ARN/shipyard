# Working on shipyard

- This checkout is the installed plugin. After editing a skill, agent, rule or hook, run `/reload-plugins`; new sessions pick up hook changes.
- Validate after touching a manifest, frontmatter or `hooks/hooks.json`: `claude plugin validate .`
- Smoke-test a hook by piping JSON into it: `echo '{"cwd":".","tool_input":{"command":"git commit -m x"}}' | hooks/commit-reminder.sh`. For `personal-only-skills.sh`, point `XDG_CONFIG_HOME` at a temp dir whose `shipyard/config` has an `EXCLUDE_ORIGIN` matching a test repo's origin.
- Release: marketplace installs are cached by version, so bump `version` in `.claude-plugin/plugin.json` in its own `chore: release x.y.z` commit.
- Evals are paid model runs. `evals/run.sh --tag fast` (about $15) after a skill change; one case with `--case <name>` (one name per run, about $1–3).
  - The eval sandbox cannot read `$HOME`, so the shipyard config, fnm's node and Apple's git shim are out of reach. Homebrew `git` and `node` in `/opt/homebrew` make code runnable there.
  - `--without <path>` drops one part; `--model <id>` after a model change. Results land in `evals/results/` (gitignored).
- `research/` holds private notes such as the roadmap. It is gitignored: read it for context, never commit it.
