---
name: find-existing-tools
description: Check whether a tool, app, library or service that already does what the user wants to build exists, and whether a dependency the user is about to add is trustworthy. Ends in one verdict - use X, extend X, build because Y, or don't build. Use before starting any new tool or feature of meaningful size, when the user asks "does something like this exist", "is there already a tool for", "should I build or use", or before adding any new dependency.
argument-hint: "<idea or package name>"
---

# Find existing tools

The cheapest code is the code someone else maintains. The second cheapest is none at all.

## Idea mode

1. Write the core job in one sentence without any technology in it ("remind me when a chore is overdue").
2. Search where real tools live, with several phrasings of the job:
   - GitHub repositories (sort by recent activity, not stars alone)
   - the package registry for the stack (npm, crates.io, Swift packages)
   - Homebrew and the Mac and iOS App Stores
   - built-in features the user already has (iOS Reminders, Shortcuts, Apple Notes, Cloudflare products, GitHub features)
   - SaaS with a free tier
3. For the best three candidates, check: does it do the core job, is it maintained (last release, open issues answered), licence, cost, privacy (where does the data go), and what the user would lose by using it.
4. Give the verdict:
   - **Use X**: it does the job well enough. Say what the user gives up.
   - **Extend X**: a plugin, config or fork covers it.
   - **Build, because Y**: Y must be concrete. Accepted reasons: the existing tools fail the core job, privacy or data ownership, it is the learning goal, or it is a small piece of a larger tool the user already owns. "Mine would be nicer" is not enough alone.
   - **Don't build**: the problem is not worth a tool. Say what to do instead.

## Dependency mode

For a package the user or an agent wants to add:

1. Confirm the exact name exists in the registry. Watch for typosquats: near-identical names, a recent first publish, a tiny download count next to a famous name.
2. Check weekly downloads, maintainers, the last release, open security advisories, and the install scripts.
3. Check whether the platform or an existing dependency already does it. Ten lines of our own code beat a dependency with transitive weight.
4. Verdict: add, use the existing thing, or write it inline.

## Output

A table of candidates (name, link, does the job?, maintained?, cost and privacy), then the verdict in one or two sentences. Facts with links, no marketing language.
