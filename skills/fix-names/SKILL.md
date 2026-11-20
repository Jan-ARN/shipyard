---
name: fix-names
description: Pick or fix names - a project name used identically for folder, repo, package and binary, and identifier names in code that say what things are in the domain's words. Use when starting a project, when the user asks "what should I call this", "better name", "rename", "the names are confusing", or as a dedicated pass over a change before review.
argument-hint: "project <idea> | <file, folder or diff>"
---

# Fix names

Good names let the user step in where an agent got stuck without reading every line. A longer name that is clear beats a short one that needs a comment.

## Project mode

Personal projects drift between names: `photo-sorter` in one place, `snapsort` in another, `PhotoSort.app` in a third. Pick one name and use it everywhere.

1. Propose three to five names. Each is short enough to type daily, says what the tool is or has a clear image, and is free on GitHub under the user's account and in the package registry if it will be published.
2. The user picks one. Use it identically, in kebab-case, for the folder, repo, package name, binary or app name, Worker or service name, and the CLAUDE.md title. A display name may use capitals ("Photo Sorter") but the same words.
3. Record it in the spec.

## Code mode

1. Build a glossary first: the ten to twenty domain concepts in scope, each with the one word the code should use. Take the words from the spec, the UI text and the database schema. Where two words name one concept, pick one.
2. Go through the scope and list names that:
   - are vague: `data`, `info`, `item`, `obj`, `value`, `result`, `temp`, `handle`, `process`, `manager`, `utils`, `helpers`;
   - lie: a `get` that writes, an `isX` that is not boolean, a `list` that is a map, a name left over from an earlier design;
   - break the glossary: a synonym, a different spelling, a technical word where a domain word exists;
   - hide units or kinds: `timeout` that is milliseconds, `price` in cents, `date` that is an ISO string;
   - are booleans that do not read as a question.
3. Propose the new name for each, with the reason in a few words. Names say what, not how: `overdueChores`, not `filteredArray`.
4. Apply the renames with the language's tooling or a project-wide search, update tests, run the project's check command.
5. Report the glossary and the renames.
