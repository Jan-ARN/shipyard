---
name: idea-council
description: Put an idea, plan or decision in front of a council of independent agents who each research it from one real angle (web and the code they are given), try to refute each other, and give the user a blunt verdict - kill, shrink or build - with the dissent kept, not averaged away. Built to not simply agree with the user. Use when the user says "council this", "tear this apart", "be honest", "is this idea any good", "should I build", "pressure-test", or when plan-new-tool reaches its council step.
argument-hint: "<idea, plan or decision>"
---

# Idea council

Models lean toward agreeing with the person asking, and an assistant asked to play devil's advocate argues weakly. So this council does not role-play disagreement. Each member gets a real angle, its own context and a duty to bring evidence. Claims survive only if another member fails to knock them down.

## Modes

- **idea** (default): judges whether to build at all, from a short brief.
- **spec**: judges a draft `SPEC.md` after `grill-me`. Same process, but members attack the plan: scope against appetite, gaps in the threat model, failure cases nobody answered, acceptance checks that cannot be observed. The user's grill answers count as evidence about their needs; members may still challenge them with outside evidence. The verdict adds a list of concrete spec changes.

## 1. Brief

Write a neutral brief of the idea (in spec mode: the draft spec plus the grill answers): the problem, the proposed solution, who it is for, the constraints. Phrase it as an open question, "Should X be built, or not?", never as "I am building X". Pass the user's answers in the third person ("The user stated that …"), never in their own words. Strip the user's enthusiasm and their reasons for liking it ("this would be so cool", "I've always wanted"). Members and the judge never see those: how sure the user sounds is what pulls a model toward agreeing. Include `find-existing-tools` results if they exist. If the topic is inside a codebase, or a lens needs the user's similar projects, paste the relevant excerpts with their `path:line`: members research the web and have no file access, so a page they read cannot steer them to local files.

## 2. Members

Spawn one `shipyard:council-member` agent per lens, all in one message so they run in parallel. Each gets the brief, its lens from `references/lenses.md`, and nothing about the other members. Default lenses: **user**, **prior-art**, **feasibility**, **abuse**, **year-two**. Add or swap a lens when the topic needs it (for example **cost** for anything paid, **data** for anything storing personal data).

Each member returns a position (kill, shrink or build), its three strongest claims each with evidence (URL, `path:line`, or a number), and the one fact that would change its mind.

## 3. Cross-refute

Collect every claim. For each claim that decides the verdict, spawn a fresh `shipyard:council-member` with lens **refuter**. It gets only the claim and its evidence, not the member's reasoning. It starts from "refuted" and must confirm the claim from its own search. Claims it cannot confirm are dropped. Claims without evidence are dropped without a refuter.

## 4. Verdict

Do not write the verdict yourself: you have seen the user's enthusiasm, and it leaks back in. Spawn one fresh `shipyard:council-member` with lens **judge**. It gets only the neutral brief, the surviving claims with their evidence, and each member's position and lens. It writes the verdict below, and you pass it to the user unchanged.

```
Verdict: kill | shrink to <smaller version> | build

Strongest case against: <the best surviving argument against, even if the verdict is build, with its link>
Strongest case for: <the best surviving argument for, even if the verdict is kill, with its link>
Dissent: <which lens disagrees with the verdict and why, in its own terms>
Would change the verdict: <the fact the user could find or test>
Dropped: <n claims refuted or without evidence>
```

## Rules

- Say "this is not worth building" when the evidence says so. The user explicitly wants the harsh reality.
- Argue about whether and what to build, not about polish, naming or style. A critic asked to find problems always finds some; keep it to problems that change the verdict.
- Never invent evidence. "I could not find data on X" is a valid claim.
- If the user pushes back, spawn a fresh judge with the old verdict, the user's counter-argument (in the third person) and the surviving claims. It must derive the verdict again from the evidence, not defend or drop the old one. If the counter-argument brings a new fact that needs research, re-run the affected lens first and give the judge its claims too.
