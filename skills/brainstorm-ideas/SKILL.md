---
name: brainstorm-ideas
description: Find genuinely new things worth building - not add-ons to the user's existing projects. Small teams of agents (inventor plus designer/UX shaper) hunt the web for evidence of unmet needs and new possibilities in different territories, every idea must be a standalone product backed by a real signal, ideas that already exist are refuted, and only at the end is the shortlist matched against a portrait of the user. Use when the user says "brainstorm", "give me ideas", "what should I build next", "I want a new project", "inspire me", or runs /brainstorm-ideas.
argument-hint: "[optional theme or constraint, e.g. 'something for musicians' or 'no web apps']"
---

# Brainstorm ideas

Two failure modes ruin agent brainstorms. Ideas come out generic (a note app, a habit tracker) or they anchor on the person (a feature for the user's scoreboard, a command for their PRs). The cure for both is the same: start from the world, not from the user, demand evidence that real people want the thing, and only use the user's portrait at the very end to pick what suits them.

## 1. Discover (kept away from the inventors)

Run `scout-sources.py` from this skill's folder and spawn one `shipyard:idea-scout` with its output. The script leaves out repos excluded in the shipyard config. The scout returns a portrait of the user and a list of their existing projects. **Do not pass the portrait to makers or shapers.** You use it in step 4, and only there. The makers get only the text of `references/capabilities.md` (what the user can build), the banned list and the user's theme.

## 2. Hunt and invent

Run `date +%s` once. The seed picks each team's far-field domain and technique from `references/teams.md`, so two runs differ.

Spawn the five teams' `shipyard:idea-maker` agents in one message. Each gets its territory, its technique, the text of `references/capabilities.md`, the banned list and the theme, all pasted into its prompt: makers and shapers read the web and have no file access. Nothing about the user's interests, projects or work.

Each maker first collects **signals**: evidence that real people have a need, or that something new became possible (a complaint thread, a feature request with many votes, a won't-fix issue, an app review pattern, a new API, a trend with numbers). Then it invents eight standalone products from those signals, at least two of them deliberately strange.

Spawn one `shipyard:idea-shaper` per team in one message, each with only its team's raw ideas and signals. It keeps two or three and turns them into cards; paste the card format from `references/teams.md` into its prompt.

## 3. Kill what exists or is not new

1. Merge the cards and drop duplicates.
2. Drop every card that is a feature of, add-on to, or mode of one of the user's existing projects (the scout's project list), or of a well-known product. Count them for the report; never present them as ideas.
3. For each remaining card, spawn a `shipyard:council-member` with lens **prior-art**, in one message. It tries to find a product that already delivers the card's core moment. If it succeeds, the card dies. If existing products are clumsy or miss the point, the card survives and the gap goes onto it.

## 4. Score, then match to the user

Score each survivor 1-3:

- **Need**: how strong is the signal? 3 means many people, in their own words, asking for this or suffering without it.
- **Fresh**: would a well-read developer say "huh, I haven't seen that"? A variation on a known category scores 1.
- **Delight**: is there a moment that makes someone smile or sigh with relief?
- **Buildable**: can the user's capabilities produce a first version in a weekend?

Drop anything with Need or Fresh below 2. Then read the portrait for the first time and add **Fit**: would this pull the user in, given their taste and interests (1-3)? Fit breaks ties; it never rescues a weak idea.

Pick five to seven cards. At most two from the work-world team. If fewer than three survive, show fewer and say so. Do not pad.

## 5. Present

Cards first, best first. Then one line on what was cut, by reason (exists, add-on to an existing project, weak signal, not fresh, duplicate).

Ask with AskUserQuestion: build one (goes to `plan-new-tool`), "more like card N" (rerun that team with the card's signal as the seed), or "none of these" (ask what felt off, add it as a constraint, rerun).

## Banned

Note-taking, to-do lists, habit or mood trackers, bookmark and read-later managers, pomodoro timers, expense trackers, generic dashboards, LLM chat wrappers, link shorteners, anything that tracks or summarises the user's own PRs, tickets, commits or calendar, and any feature for the user's existing projects. An idea in a banned category passes only if its core is something the category has never done.

## Rules

- Web searches use generic terms only. Never put employer-internal names, customer names, ticket contents or personal details into a query.
- Every card cites at least one signal with a link. A card without a signal is cut.
- Makers do not self-censor; shapers and the checks do the cutting.
- Do not explain away a pattern in the results. If most cards cluster around one theme, say so as a weakness of the run.
