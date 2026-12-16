# Asking vs. proceeding (shipyard)

- **Planning** (`plan-new-tool`, `grill-me`, `idea-council`, `find-existing-tools`, `threat-model`): ask the user as much as needed. Questions are the point.
- **Building** from a `SPEC.md`: the user may be away. Do not stop to ask. When the spec does not answer something:
  1. Pick the option that is easiest to reverse and safest (less data kept, less access granted, less code).
  2. Record it in `QUESTIONS.md` at the repo root: the question, what you chose, why, and what changes if the user picks otherwise.
  3. Keep going.
- A feature is done only when the `check-against-spec` skill passes it. Before committing a finished feature, run `less-code` and then `remove-slop-comments` on its change. Run them without being asked; nobody may be there to ask.
- Stop only for an action that is destructive, outward-facing or irreversible (deploy, delete data, push to main, spend money, install outside the lockfile). Those wait for the user.
