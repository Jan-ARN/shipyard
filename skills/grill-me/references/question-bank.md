# Question bank

Areas to cover and the questions the user tends not to ask themselves. Pick the ones that matter for this idea and make each concrete with options.

## Problem and appetite
- What do you do today instead, and what exactly goes wrong with that?
- How often does this problem come up? Weekly use, or once a year?
- How many evenings is this worth? What would you cut to fit that?
- What is the smallest version you would still use every week?
- How will you know it worked, a month after launch?

## Users and access
- Only you, specific people (who?), anyone with a link, or the public?
- Do other users have different rights? Can one of them break things for the others?
- How does a new person get access, and how do you remove someone?
- What happens when you lose your phone or passkey?

## Data
- What exactly is stored? Anything personal, health, location, money, other people's data?
- Where does it live, and who besides you can read it (hosting provider, third-party APIs, an LLM)?
- How long is it kept? Can a user delete their data, and does deletion really delete?
- What does a backup look like, and have you restored one? Can you export it if you move away?
- What is the worst thing a leak of this data would cause?

## Failure and edge cases
- No network, or a flaky one: what still works?
- Two devices or two people edit the same thing at once: what wins?
- A background job, push or sync silently stops for a week: how would you notice?
- Bad input: empty, huge, duplicated, malicious, a different language or time zone?
- Daylight saving, leap days, recurring dates, the end of the month?

## Platform and stack
- Web app, PWA, local tool, CLI or native Mac app, and why that one?
- Which platform limits apply (iOS PWA push and storage limits, Worker CPU time, D1 size, API rate limits)?
- Which of your existing projects is closest, and what do you reuse from it?

## Security (feeds threat-model)
- What would an attacker want from this: the data, your accounts, your money, your server?
- Which endpoints are reachable without login? Why each?
- Does anything call an LLM or run user-supplied content? What can that output trigger?
- Which secrets exist, and where do they live?

## Lifetime and cost
- Who fixes it when an API or dependency changes in a year? How much time per month is acceptable?
- What does it cost at the expected use and at ten times that? Which free tier could end?
- What happens to the data and users if you stop maintaining it?

## Scope
- What could reasonably be part of this and is deliberately out (non-goals)?
- Which part could eat the whole appetite (rabbit hole)? How do we cut it down?
- What will you not build, even if it looks easy (no-go)?
