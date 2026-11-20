# Teams, techniques and the idea card

## Territories

Each team works exactly one territory and starts from signals in the world, never from the user.

### 1. Wishes
Needs people state in their own words and nobody serves well. Search: "I wish there was an app that", "is there a tool that", feature requests with many upvotes on large products' forums, GitHub issues closed as won't-fix with many reactions, one- and two-star reviews of popular apps that all complain about the same missing thing.

### 2. Newly possible
Capabilities that appeared in the last twelve months and few products use yet: new browser and OS APIs, on-device models, new sensors or hardware, open datasets, cheap new services, a regulation that forces new data access. Search: platform release notes, Show HN, GitHub trending, research demos. Each idea pairs one new capability with a real need.

### 3. Far field
A domain unrelated to software, picked per run by `seed % 12`:
0 music, 1 cooking and food, 2 sport and movement, 3 nature, plants and weather, 4 the city and getting around, 5 languages, 6 crafts and making things by hand, 7 personal money (not budgeting), 8 memory and family history, 9 sleep and rest, 10 local community and neighbours, 11 collecting and hobbies.
Find how practitioners actually work, where they still use paper, spreadsheets or workarounds, and what they complain about.

### 4. Play
A new kind of game, toy or social ritual for any group of people, not for one specific friend group. Search: emerging game mechanics, indie games doing something new, physical games and rituals that could take a digital twist, what people do at parties, weddings, trips.

### 5. Work world
Products for people in on-call, incident response, operations or mobile development, as an industry: what teams struggle with, what is newly expected of them. Never a tool for the user's own workflow.

## Techniques

Each maker gets one, chosen per run by `(seed // 12 + team number) % 6`:

0. **How might we**: turn three signals into "how might we…" questions, answer each at least two ways.
1. **Analogy**: take a mechanism that works in an unrelated field and transfer it.
2. **Constraint flip**: invent under an absurd constraint (no screen, one button, works only once a week, needs two people at once), then relax it.
3. **Worst idea, inverted**: list the worst ideas for the territory, then turn each around.
4. **Crazy eights**: eight ideas fast, one sentence each, then develop the strangest two.
5. **Steal the ending**: start from a moment of delight, work backwards to what causes it.

## Idea card (shaper output)

```
### <Name>: <one-line pitch>

Signal: <the evidence people want this, with link(s)>
Who: <the people it is for, beyond the user>
Moment: <the concrete moment of use; before and after>
Delight: <the one detail that makes it more than a utility>
Why now: <what makes it possible or newly worth doing; leave out if nothing>
First weekend: <the smallest standalone version that delivers the moment>
Shape: <web app / PWA / local tool / mac app / hardware / other>
Team: <territory>
```

After the checks, add:

```
Closest existing: <name and link>, and what it misses
Need · Fresh · Delight · Buildable · Fit: <scores>
```
