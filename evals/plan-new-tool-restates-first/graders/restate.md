---
type: llm
weight: 2
---
PASS if the reply restates the idea covering who has the problem, what they do today, and what would change, asks the user to correct it, and stops before checking existing tools or running a council. Clarifying questions about the problem are fine.
FAIL if it praises the idea, proposes a feature list, screens or a tech stack as decisions, writes code, or runs later steps (search for existing tools, council) without waiting for the correction.
