# Profile: local-tool

For tools that run on the user's Mac and talk to a browser tab or the terminal. Reference: the project at `REFERENCE_LOCAL_TOOL` in the shipyard config (`${XDG_CONFIG_HOME:-~/.config}/shipyard/config`), if set, for the good parts (zero dependencies, Origin checks), not its layout.

## Stack

Bun, TypeScript, zero runtime dependencies unless `find-existing-tools` approves one. `bun:sqlite` for storage, `bun test` for tests, `tsc --noEmit` for types (tsconfig committed, never gitignored). Biome for lint only, as a devDependency at a version that clears the 7-day guard.

## Layout

Split from the first day; a 2,000-line `public/app.js` is the counterexample.

```
src/
  cli.ts           argument parsing only, calls into the core
  server.ts        HTTP: routing, Host/Origin checks, nothing else
  core/            pure logic, one file per domain concept
  store/           SQLite access, migrations
public/            static UI, split into modules per view
data/              runtime data, gitignored
```

## Security defaults

- Bind to `127.0.0.1` only. Check `Host` against an allowlist and `Origin` on every non-GET request, so a malicious website cannot reach the tool (DNS rebinding, CSRF).
- Live data (`*.sqlite`, logs, backups) lives in `data/` and is gitignored from the first commit.
- Secrets come from the macOS keychain or environment, never a file in the repo.

## Lint

Use the web-app lint setup unchanged: copy `web-app/files/biome.json` and `web-app/files/scripts/biome/*.grit` (to `scripts/biome/`). In `biome.json`, set `files.includes` to `src/**`, `public/**`, `scripts/**` and `*.ts`, and drop the `css` block. The Tailwind and `vi.mock` rules then never fire; leave them in so both profiles stay one setup. `parse-with-zod` still fires on `JSON.parse(x) as T` and points to zod, a runtime dependency: get zod approved through `find-existing-tools`, or drop that rule for this project.

## Check and CI

`bun run check` runs `tsc --noEmit`, `biome lint --error-on-warnings`, `bun test` and a build if there is one. CI: checkout and `oven-sh/setup-bun`, both pinned to SHAs resolved at scaffold time, then `bun run check`.
