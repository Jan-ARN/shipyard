---
name: plan-new-tool
description: Take a rough idea for a personal tool, app or script to an agreed SPEC.md before any code is written - checks whether it already exists, puts it in front of an adversarial council, grills the user on what they have not thought through, threat-models it, then hands a fresh session a spec to build from. Use when the user says "I want to build", "new tool", "new project", "I have an idea for", "would it be cool if", or runs /plan-new-tool. Not for changes inside an existing project; use grill-me for those.
argument-hint: "<the idea in a sentence or two>"
---

# Plan new tool

The user usually arrives with a rough outline. This skill turns it into a spec a senior engineer would recognise as planned: the problem is real, the scope fits the effort, the risks are named, and the security was decided before the code.

Planning is the phase where questions are welcome. Building comes later, from the spec, without the user.

## Size

Plan as much as a mistake would hurt later. **Full** when the tool stores data, has users besides the user, has a network surface, or calls an LLM. Otherwise **short**. When unsure, full.

Full runs every step. Short skips the second council, writes a short spec and no ADRs.

## Steps

Work in a folder `<PROJECTS_DIR>/<tool-name>/` (`PROJECTS_DIR` in `${XDG_CONFIG_HOME:-~/.config}/shipyard/config`, default: the parent of the current directory) only once the council says build or shrink. Until then, keep notes in the scratchpad.

1. **Restate.** Write the idea back in three lines: who has the problem, what they do today, what would change. Ask the user to correct it. Do not praise the idea. Once it is right, state the size and why in one line. The user can overrule it.
2. **Vet.** Run `find-existing-tools`. If the verdict is "use X", stop and say so plainly. The user can still overrule, and that reason goes into the spec.
3. **First council.** Run `idea-council` in idea mode on the restated idea plus the vet result. If the verdict is kill, stop and say so. The user can overrule; the strongest counter-argument goes into the spec's pre-mortem.
4. **Grill.** Run `grill-me` in new-project mode. This is the longest step. It fills every section of `SPEC.md` except the threat model. If an answer hits a full-size criterion, switch to full and say so.
5. **Threat-model.** Run `threat-model` on the design from the grill. When nothing crosses a trust boundary, it may be a few lines.
6. **Name.** Run `fix-names` in project mode to pick one name for folder, repo, package and binary.
7. **Draft the spec.** Fill `templates/SPEC.md` from this plugin from the grill answers and the threat model. Full: every section. Short: Problem, Verdict so far, Goals, Non-goals, Users and data, Threat model and Acceptance checks, plus any section an earlier step wrote into.
8. **Second council (full only).** Run `idea-council` in spec mode on the draft. This round sees the user's answers, so it judges the real plan, not the rough idea. Apply what survives: cut scope, close gaps, add checks. If it reopens a question only the user can answer, ask it with `grill-me`, then update the draft. If the verdict flips to kill, say so plainly.
9. **Agree.** Full: record every real choice between alternatives as an ADR from `templates/ADR.md` in `docs/adr/`. Show the user the spec, with a short list of what the second council changed if it ran, and wait for "agreed".
10. **Scaffold.** Only after the user said "agreed" in step 9: planning ends here and building starts. Run `create-project` with the profile the spec chose. Never run it earlier.
11. **Hand off.** Fill `features.json` from the acceptance checks, all `failing`. Give the user the line to paste into a fresh session in the new repo, with the project's real check command filled in:

    ```
    /goal Build from SPEC.md, one feature at a time, with the build-from-spec skill. Done when: the latest /check-against-spec report in this session marks every feature in features.json as passing, `<check>` passes in this session, /less-code and /remove-slop-comments ran on the final change, and the session ends by printing QUESTIONS.md in full and every test file the build deleted or changed, each with its reason.
    ```

    `/goal` makes Claude Code itself refuse to stop until a judge model sees that condition met. The judge reads only the conversation, so the condition names reports, command runs and printed files that appear in the session, not "it works" or the contents of a file nobody printed. The build session follows the autonomy rule: no questions, choices go to `QUESTIONS.md`. Tell the user to start that session in `/sandbox`: the never-push and never-deploy rules are otherwise only text and the project's deny list.

## Rules

- Size decides how much is written, never whether `find-existing-tools`, the first council, `grill-me` or `threat-model` run.
- Do not soften a kill or "use X" verdict to keep the user happy. The user asked for the truth.
- No code before the spec is agreed. Mockups (from `ui-concept`, if installed) are fine.
