# Build principles

From poteto-mode's principle skills in Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT, see `../LICENSE`). Only those the shipyard craft rule does not already cover. Apply the one whose trigger matches.

## Foundational Thinking

Before writing logic. Get the data shape right first. Define core types early, trace every access pattern, and choose structures that match the dominant paths. DRY the structure, not every line. Before sharing state between actors, ask what happens if another actor modifies it concurrently; if the answer is not "nothing", isolate. Scaffold first: whatever helps every later phase (CI, tests, shared types) goes first, after removing dead code.

## Model the Domain

Stateful or branch-heavy code. Encode the domain in a structure instead of scattered conditionals: a state machine instead of booleans or phase checks, a typed model instead of loose parameters, a map, registry or discriminated union instead of branching across files, a reducer instead of ad hoc mutations. Do not force it: keep boring code when the shape is clear, local and unlikely to grow, and distrust an abstraction that adds indirection without removing branches or invalid states. The sign you skipped this: a feature that grows an if/else chain by one more branch, or a second boolean that must stay in sync with the first.

## Type System Discipline

Designing types or signatures. Make the compiler reject impossible states, mismatched primitives and unhandled variants. If two arguments share a primitive type but mean different things, give each its own branded type and validate once at creation. When a schema owns a shape, derive the type from it instead of hand-writing a parallel one.

## Redesign From First Principles

Integrating a new requirement. Do not bolt it on. Read every affected file, ask "if we wrote this from scratch with this requirement, what would we build?", propagate the change through every reference (types, docs, examples), and deliver that redesign in increments.

## Subtract Before You Add

Sequencing an addition or refactor. Remove complexity first, then build. Cut before you polish. Design for observed usage, not speculative edge cases: no validators, parsers or guards beyond what the spec demands. Leave the design a little simpler behind the same or a smaller surface.

## Experience First

Product or scope tradeoffs. When implementation convenience conflicts with the user's experience, choose the experience. Every feature, control and option must be justified; three polished features beat ten rough ones. Get the details right: transitions, alignment, feedback, error states. The user is whoever consumes the work, including the engineer who maintains it next.

## Build the Lever

Any non-trivial repeated work. Build the tool that does it (codemod, script, generator, rerunnable check) instead of editing by hand. Do the first unit by hand, then build the tool and prove it by rerunning it on that unit. Make it safe to rerun. Build the smallest script that does the job, never a framework.

## Make Operations Idempotent

Commands, sync, migrations, anything that runs amid crashes and retries. Converge to the correct state however many times it runs and wherever the previous run stopped. Read the current state, compare it to the goal, apply only the difference. Anything a run leaves behind (lock, temp file, half-written record) must be recognisable as stale by the next run. Write to a temporary path and rename it into place. The test: what if this runs twice, or the previous run crashed at every possible point?

## Separate Before Serializing Shared State

Concurrent actors (parallel builders, workers, tabs) might write the same file, branch, key or object. First ask whether they need one shared object or are publishing independent facts. Default to giving each its own file, key or directory and merge where the state is read. Only for a real invariant, serialize structurally (one writer, a lockfile, sequential phases, compare-and-swap). Instructions are not concurrency control.

## Sequence Work into Verifiable Units

Multi-step work. Order it as small units that each end in a state you can check, and do not advance until the current one is green: known-good state, one change, run the check, proceed. Deliver in the order that proves the work: the failing test before the fix, the subtraction before the reshape, the baseline before the treatment. Each commit lands on its own.

## Prove It Works

Before declaring anything done. Check the real thing directly: run the feature, read the actual value, inspect the diff. Proxies (file mtimes, self-reports, cached output, "it compiles") do not count. When a check fails, suspect the observation method before the system. A script that reruns the comparison beats a one-time look.

## Test Behavior, Not Implementation

Writing, changing or keeping a test. A test claims what users of the code can observe: return values, errors, state they can read back, effects on outside systems. Judge it against two imagined edits. Break the behavior: if the test still passes, it proves nothing (loose assertion, expected value computed by the code under test, asserting data the test built itself). Change the internals but keep every observable result: if the test fails, it is pinned to the implementation. Keep tests that catch the first and survive the second. Derive the expected value from the requirement. Pair "this never happens" with a case where it does. Assert the error type callers branch on, not the message.

## Fix Root Causes

Debugging. The root cause is the first place the system did something it should not, or failed to handle a state it should. Reproduce first, ask "why" until the answer is a wrong decision in the code, and instrument when stuck. If the triggering state is legitimate, handle it where the code broke; if it should never exist, a check there hides the bug, so find what produced it. Guards, retries, swallowed errors, clamped values and discarded state are the usual ways to hide one. Fix the pattern, not the instance: find every place with the same fault.

## Attack the Premise

Two or more fixes sharing one premise failed the same check. Write the premise down: the one sentence every failed fix assumed. Before the next fix, make an observation that would come out differently if the premise were false. Look at how the failures are distributed, not only how large they are. If the evidence contradicts the premise, look for what the failures share that it did not predict.
