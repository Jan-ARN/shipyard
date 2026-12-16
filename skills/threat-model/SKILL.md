---
name: threat-model
description: Use when planning a tool or feature that has users, a network surface, stored data, secrets or an LLM call, when the user asks "how could this get hacked", "is this secure", "threat model", or when plan-new-tool reaches its threat-model step. Maps trust boundaries, walks STRIDE and turns each mitigation into a test in SPEC.md. For existing code, use a security-audit skill if one is installed.
argument-hint: "<spec or feature>"
---

# Threat model

Security decided at plan time costs a sentence. Bolted on later it costs a rewrite. This follows the four questions of the Threat Modeling Manifesto: what are we working on, what can go wrong, what are we going to do about it, did we do a good job.

## 1. What are we working on

From the spec, draw the system as a short list, not a diagram:

- **Actors**: the user, other users, anonymous visitors, automated clients, the LLM.
- **Components**: browser app, worker or server, database, queues and cron, third-party APIs.
- **Data**: what is stored and how sensitive.
- **Trust boundaries**: every place data crosses from less trusted to more trusted (browser to API, API to DB, webhook in, LLM output back into the app, a local server reachable by a browser tab).

## 2. What can go wrong

At each trust boundary, walk STRIDE and keep only the threats that are plausible for who can reach it:

- **S**poofing: someone pretends to be a user or a service.
- **T**ampering: data is changed in transit, in storage, or by a crafted request.
- **R**epudiation: an action cannot be traced to who did it, where that matters.
- **I**nformation disclosure: data leaks through responses, errors, logs, URLs, caches, other users.
- **D**enial of service: someone exhausts it, or runs up the bill.
- **E**levation of privilege: a user reaches another user's data or an admin action.

If the tool calls an LLM, also walk the OWASP Top 10 for LLM Applications (2026): prompt injection, sensitive information disclosure, excessive agency, unbounded consumption, hidden context exposure (system prompts, tool schemas, memory leaking out), improper output handling. If the LLM can call tools or act on its own, add the OWASP Top 10 for Agentic Applications (2026), above all goal hijack and tool misuse.

Then apply the Rule of Two (Meta, 2025): within one run, an agent may have at most two of [A] reads untrusted input, [B] reaches private data or secrets, [C] changes state or sends anything out. A design with all three needs a human approval step or a split into separate agents. Prefer removing one leg.

If the tool stores data about people other than the user (a partner, friends, a LAN group), also walk LINDDUN's privacy questions at each store: can records be linked to one person, identified, or seen by someone who should not know they exist; does anyone learn their data is kept; can they have it deleted.

Always check these, because the user's projects have hit them before: session lifetime, login without a rate limit, secrets compared without constant time, a failed auth or permission check that does not deny, missing CSP, a local server reachable by any website (DNS rebinding, missing Origin check), secrets in the client bundle, unpinned CI actions with write tokens.

## 3. What are we going to do about it

For each threat, exactly one of:

- **Mitigate**: the concrete control (schema at the boundary, per-user authorization check, rate limit, CSP, short session TTL, Origin check, output encoding).
- **Remove**: change the design so the threat cannot exist (do not store it, do not expose it, no public endpoint). Prefer this.
- **Accept**: why the risk is acceptable for this tool, in one sentence. The user must agree.

Start from `references/security-baseline.md` in this skill's folder; only deviations need discussion.

## 4. Did we do a good job

Every mitigation becomes an acceptance check in the spec: a test (an unauthenticated request is rejected; user A cannot read user B's list), a lint rule, or a header check. Mitigations without a check are not done.

## Output

The spec's Threat model section:

```
Boundaries: <list>
| Boundary | Threat (STRIDE) | Decision | Control or reason | Check |
Accepted risks: <list, each agreed by the user>
```

Keep it to threats that matter. Ten real rows beat fifty generic ones.
