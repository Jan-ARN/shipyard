# <tool-name>

<One sentence: what it is and who uses it.> <Stack in one line.> See `SPEC.md` for scope and non-goals.

## Commands

- `<install>`
- `<dev>`
- `<check>`: typecheck, lint, tests and build. Must pass before a change is done; CI runs the same.
- Never run `<deploy>` or remote migrations. Deploying is the user's job.

## Done means

A feature is done when `/check-against-spec` passes it against `SPEC.md`. Run `/less-code` and `/remove-slop-comments` on each finished feature before committing it. Open choices go to `QUESTIONS.md`, not to a question in chat.

To build unattended, start the session with:

```
/goal Build from SPEC.md, one feature at a time, with the build-from-spec skill. Done when: the latest /check-against-spec report in this session marks every feature in features.json as passing, `<check>` passes in this session, /less-code and /remove-slop-comments ran on the final change, and the session ends by printing QUESTIONS.md in full and every test file the build deleted or changed, each with its reason.
```

## Rules for this project

From `SPEC.md` and its threat model. Each one says what it protects.

- <Non-goal from the spec: do not build X.>
- <Security rule from the threat model, e.g. every write checks Origin.>
- A mistake the user corrects twice becomes a lint rule in `<lint config>`, with a test that fails on the original bad code. Only if no rule can express it, a one-line comment where it would happen again. Agents copy what they see, so bad code must not be left as an example.

## Where things live

- `<path>`: <what goes there>

## Traps

Things the code does not tell you and that a reader would get wrong.

- <...>

## Decisions not visible in the code

- <Decision>, see `docs/adr/<NNNN>-<name>.md`.
