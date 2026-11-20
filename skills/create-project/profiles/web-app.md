# Profile: web-app

Reference project: the one at `REFERENCE_WEB_APP` in the shipyard config (`${XDG_CONFIG_HOME:-~/.config}/shipyard/config`), if set. Read its CLAUDE.md and layout before scaffolding; copy patterns, not domain code.

## Stack

React 19, Vite, Tailwind 4, zustand, zod; Hono on Cloudflare Workers with D1 (and a Durable Object only if the spec needs live push); vitest; Biome for lint only (no formatter); TypeScript strict with `noUncheckedIndexedAccess`.

## Layout

```
src/
  main.tsx
  pages/<page>/{Page.tsx, components/, store/}
  shared/          reused UI
  domain/          pure rules and zod schemas for everything crossing a boundary
  lib/             small platform helpers
  styles/app.css   tokens in @theme
worker/
  main.ts          wrangler entry
  index.ts         Hono routes
  signed-token.ts  from files/, do not rewrite
  migrations/
public/_headers
scripts/{check-exports.ts, biome/*.grit}
```

## Copy from `web-app/files/`

- `tsconfig.json`, `biome.json`, `scripts/` (unused-export check and four Grit rules), `public/_headers` (CSP and security headers), `.github/workflows/check.yml` (SHAs are current as of Nov 2026; re-resolve if older than a few months), `worker/signed-token.ts` with its test.
- `package.json` scripts: `typecheck`, `lint` (`biome lint --error-on-warnings`), `check:exports`, `test`, `build`, and `check` chaining all of them. Copy the script names from the reference project, if there is one; install current versions that clear the 7-day guard.

## Security defaults

- Sessions: `issueToken(secret, subject, lifetimeMs)` with a lifetime in days from the spec (default 30), never a year. Cookie `HttpOnly; Secure; SameSite=Strict`.
- Rate-limit login with the Workers rate limiter binding.
- Every route parses its body and params with a zod schema from `src/domain/`.
- Secrets in `.dev.vars` locally (gitignored) and `wrangler secret` in production. Never in `wrangler.jsonc`.
- `wrangler.jsonc`: `run_worker_first: ["/api/*"]` and SPA fallback.

For PWA plumbing use the `app-shell` skill; for the look use `ui-concept`, then `house-style`.
