# <Tool name>: spec

Status: draft | agreed · Date: <YYYY-MM-DD> · Profile: web-app | local-tool | mac-app

## Problem

Who has which problem today, and how they cope with it now. Two to four sentences, no solution.

## Verdict so far

- Prior art (`find-existing-tools`): <use X / extend X / build because Y>
- Council (`idea-council`): <kill / shrink / build>, and the strongest case against that is still standing.

## Goals

- <Outcome a user can observe.>

## Non-goals

Things that could reasonably be goals and are deliberately out.

- <...>

## Appetite

How much time this is worth (e.g. three evenings). The scope below fits the appetite, not the other way round.

## Users and data

- Who uses it: only the user / named people / anyone with the link / public.
- What is stored, where, how sensitive, how long, who can delete it, how it is backed up or exported.
- Accessibility target: WCAG 2.2 AA unless a reason is written here.

## Design

The shape, in as few parts as possible. Each piece of state has one owner. Name the parts with the words they will have in the code.

## Alternatives considered

| Option | Why not |
|---|---|
| Do nothing / keep the current workaround | |
| Existing tool or library (from `find-existing-tools`) | |
| <Other shape> | |

## Threat model

Output of `threat-model`: what we are building (trust boundaries), what can go wrong (per boundary), what we do about each, and how we check it.

## Rabbit holes and no-gos

- Rabbit hole: <the part that could eat the appetite>, and how it is cut down.
- No-go: <what will not be built, even if it seems easy>.

## Pre-mortem

It is six months later and this tool failed or was abandoned. The most likely reasons:

1. <...>

## Decisions the build may make alone

Open choices the build can settle on its own, picking the safest, most reversible option and recording it in `QUESTIONS.md`.

## Acceptance checks

What `check-against-spec` grades against. Each check is something that can be observed in the running tool or a test.

- [ ] <...>
