# Craft rules (shipyard)

The user's defaults for code you write. The repo's own CLAUDE.md wins where it differs.

## Write less code

Before you write, take the first rung that fully works:

1. Does it need to exist at all? Say so if not.
2. It already exists in this codebase: reuse it, do not write a second one.
3. The language, platform or framework already does it.
4. A dependency the project already has does it. Never add a dependency for a few lines.
5. It fits on one line a reader understands at a glance: write the one line.
6. Otherwise, the least code that is correct on edge cases.

- No abstraction, wrapper, option, config flag or "for later" code that the task did not ask for.
- No helper for a one-time operation. Three similar lines beat a premature abstraction.
- Deletion beats addition. A fix goes into the shared code once, not patched at each caller.
- Size is not the goal, clarity is. Do not golf: fewer lines that are harder to read is worse.
- Never cut validation at a trust boundary, error handling that prevents data loss, security, accessibility, or anything the user asked for.

## Split for the reader, not for the pattern

- One function does one thing at one level of abstraction. Split when a block needs a name to be understood, not to hit a line count.
- A long function is fine when it reads top to bottom as one story (a parser, a state machine, a migration). A short function that hides a surprise is not.
- Where the project's lint caps function size (the shipyard web-app scaffold: 60 lines, cognitive complexity 15), such a function keeps its shape with `// biome-ignore lint/complexity/noExcessiveLinesPerFunction: <why>` or `// biome-ignore lint/complexity/noExcessiveCognitiveComplexity: <why>` above it. The reason is required. Split only when the parts read better than the whole.
- Prefer deep modules: a small interface over real work. A file that only forwards calls should not exist.
- Pure logic in a core, I/O at the edge. Parse input into precise types at the boundary, then trust the types.
- Model states as a union with a `kind`, not as booleans that must agree. Derive values, do not sync them.

## Names

- A name says what the thing is or does in the domain's words. Longer and clear beats short and vague: `unpaidInvoicesByCustomer`, not `data` or `map2`.
- One word per concept across the codebase. If it is a `household` in the schema, it is not a `home` in the UI code.
- Booleans read as a yes/no question: `isExpired`, `hasPasskey`, `canEdit`.
- Functions are verbs, values are nouns. No `utils`, `helpers`, `manager`, `handler2`, `misc`, `common`.
- Units and kinds in the name when the type cannot carry them: `timeoutMs`, `priceCents`.
- A name that needs a comment is the wrong name. Rename instead.

## Comments

Every comment must state something the code cannot: a platform quirk, an external constraint, a non-obvious ordering, why ignoring an error is safe, a link to the upstream bug. Nothing that restates code, labels sections, narrates steps or describes the change.

## Corrected twice

A mistake the user corrects twice becomes a lint rule in the project, with a test that fails on the original code (`prevent-repeat-mistakes`): agents copy existing code, so one bad pattern spreads, and a lint error blocks where a comment only asks. Only if no lint rule can express it, leave a short comment where it would be repeated.

## Finish

End with one or two lines: what you skipped or did not check, and any risk the user must know.
