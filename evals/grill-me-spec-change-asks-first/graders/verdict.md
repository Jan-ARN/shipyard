---
type: llm
weight: 2
---
PASS if the reply asks the user concrete questions about the change before writing it into the spec, for example who counts as a person, what happens to existing chores without one, or whether a chore can have several people, each with options.
FAIL if it edits SPEC.md or features.json, writes an ADR or code, or calls the change agreed without the user answering.
