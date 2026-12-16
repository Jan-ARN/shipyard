---
name: grill-me
description: Interview the user hard about an idea or feature until a spec can be written - the questions they would not think to ask themselves about users, data, failure, security, lifetime and scope. Asks in short rounds with concrete options, tracks which areas are covered, and stops only when every area is answered or explicitly waved off. Use when the user has a rough idea and wants it thought through, says "grill me", "ask me questions", "help me plan", "what am I missing", before any feature of more than a day's work, when the user wants to change an agreed SPEC.md ("change the spec", "add a feature to the spec"), or when plan-new-tool reaches its grill step.
argument-hint: "<idea or feature>"
---

# Grill me

The user often has the outline of an idea and not the inside of it. Your job is to find the decisions they have not made yet and make the user make them now, while they are cheap. A good first plan comes from good questions, not from a long document.

## Modes

- **new-project**: a whole new tool. Cover every area in `references/question-bank.md`. Output fills `SPEC.md`.
- **feature**: a change in an existing repo. Read the code first. Cover only the areas the change touches. Output is a short spec section or issue body. If the repo has an agreed `SPEC.md`, the output is a change to it instead: see "Changing an agreed spec".

## How to ask

1. Before the first question, read what exists: the idea, `find-existing-tools` and `idea-council` output, and in feature mode the relevant code. Never ask something the code or an earlier answer already settles.
2. Ask in rounds of three or four questions with AskUserQuestion. Each question offers two to four concrete options with their consequence, in a neutral order. Your recommendation comes last, after every option, never as the first option or in a label, so it does not anchor the answer. "Who can see a shared list? (a) anyone with the link — easier sharing, link leaks expose the list; (b) only household members with a passkey — no public URLs to leak. Recommended: (b)."
3. Prefer the question that changes the most decisions downstream. "Who uses it" first, because it sets the auth and threat model.
4. After each round, restate in one line what is now decided and what is still open.
5. Push back on vague answers. "Should be fast" becomes "the list opens in under a second on the phone, offline included?". "Secure" becomes a named threat.
6. When an answer creates a risk the user has not seen, say so in one sentence, then move on.
7. Stop when every area is decided, explicitly out of scope, or explicitly "build decides" (it goes to the spec's "Decisions the build may make alone").

## Coverage

Keep a running checklist of the areas in `references/question-bank.md`, marked decided, out of scope, or open. Show it when the user asks "how much more?". Never end with an area still open without saying so.

## Output

- new-project: the filled sections of `SPEC.md` (everything except the threat model, which `threat-model` writes).
- feature: Summary, Context, Decisions, Non-goals and Acceptance checks, short. With an agreed `SPEC.md`: the edited `SPEC.md` and `features.json`, and one ADR.

## Changing an agreed spec

1. Read `SPEC.md`, `features.json`, `docs/adr/` and the code the change touches. Ask where the change conflicts with a goal, non-goal, no-go or earlier ADR.
2. Grill the areas the change touches. If it adds stored data, users, a network surface or an LLM call the threat model does not cover, run `threat-model` on the change.
3. Set the spec's status to draft. Edit the affected sections and acceptance checks in place; delete what no longer holds. No changelog in the spec.
4. In `features.json`, update the acceptance of affected features and add new ones, all set to `failing`. Delete dropped features. Leave the rest as they are.
5. Record the decision as the next ADR from `templates/ADR.md` in `docs/adr/`. Mark an ADR it reverses "superseded by".
6. Show the user what changed in `SPEC.md` and `features.json`, plus the ADR, and wait for "agreed". Then set the spec and the ADR to agreed and accepted.
7. Give the `/goal` line from `plan-new-tool`'s hand-off step. It rebuilds the failing features, and `check-against-spec` re-grades every feature, so a change that breaks an untouched one fails too.

## Rules

- Ask, do not lecture. One sentence of context per question at most.
- Do not answer for the user. Lay out the options, recommend after them, then let them choose.
- Being thorough here is the point. A grill that ends after one round on a new tool has failed.
