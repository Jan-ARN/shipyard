# Profile: web-app

Reference project: the one at `REFERENCE_WEB_APP` in the shipyard config (`${XDG_CONFIG_HOME:-~/.config}/shipyard/config`), if set. Read its CLAUDE.md and layout before scaffolding; copy patterns, not domain code.

## Stack

React 19, Vite, Tailwind 4, zustand, zod; Hono on Cloudflare Workers with D1 (and a Durable Object only if the spec needs live push); vitest; Playwright for browser tests; `@types/node` for the scripts; Biome for lint only (no formatter); TypeScript strict with `noUncheckedIndexedAccess`.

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
e2e/               Playwright tests, *.spec.ts
public/_headers
scripts/{check-exports.ts, biome/*.grit}
```

## Copy from `web-app/files/`

- `tsconfig.json`, `biome.json`, `scripts/` (unused-export check and five Grit rules), `public/_headers` (CSP and security headers), `.github/workflows/check.yml` (SHAs are current as of Nov 2026; re-resolve if older than a few months), `worker/signed-token.ts` with its test.
- `package.json` scripts: `typecheck`, `lint` (`biome lint --error-on-warnings`), `check:exports`, `test`, `build`, and `check` chaining all of them. Copy the script names from the reference project, if there is one; install current versions that clear the 7-day guard.
- `test:e2e` runs `playwright test`. It is not part of `check`, which stays fast. `@playwright/test` is a devDependency at a version that clears the 7-day guard. The browser is a separate download with no cooldown (`npx playwright install chromium`); ask the user before running it.

## Test strictness

- Vitest config, in `vitest.config.ts` or the `test` block of `vite.config.ts`: `test: { expect: { requireAssertions: true }, exclude: [...configDefaults.exclude, "e2e/**"] }`, with `configDefaults` from `vitest/config`. A test without an `expect` fails; `assert` and `.should` do not count.
- `playwright.config.ts`: `testDir: "e2e"`, so Playwright does not pick up the vitest files. `webServer` starts the dev server (`command`, `url`, `reuseExistingServer: !process.env.CI`) and `use.baseURL` points at it.
- `biome.json` fails a function over 60 lines (blank lines not counted; test files exempt) or over cognitive complexity 15. When a long function really reads best as one piece (a parser, a state machine, one lookup table), put `// biome-ignore lint/complexity/noExcessiveLinesPerFunction: <why>` above it, or `noExcessiveCognitiveComplexity: <why>` for the complexity limit; the reason is required.
- `biome.json` sets `noFloatingPromises` to error. It is a nursery rule, so a Biome upgrade can change it; keep it on.
- The Grit rules: no interpolated Tailwind classes, parse with zod instead of a type assertion, no `vi.mock` of our own modules, no `toBeDefined`/`toBeTruthy`/`toBeFalsy`, and no `catch` that drops the error without a comment saying why.

## Security defaults

- Tokens: `issueToken(key, { subject, purpose }, lifetimeMs)` and `verifyToken(keys, token, purpose)`. One purpose per use (`session`, `magic-link`, ...), so a token for one is never accepted as another. Keys are `{ id, secret }` with a secret of at least 32 random bytes; to rotate, sign with the new key and keep the old one in `keys` until its tokens expire.
- Sessions last `7 * DAY_MS` unless the spec says otherwise; `issueToken` refuses more than 30 days. When the spec needs logout everywhere or revoking a stolen session, keep a session row in D1, use its id as `subject` and check the row on every request. Cookie `HttpOnly; Secure; SameSite=Strict`.
- Rate-limit login with the Workers rate limiter binding.
- Every route parses its body and params with a zod schema from `src/domain/`.
- Secrets in `.dev.vars` locally (gitignored) and `wrangler secret` in production. Never in `wrangler.jsonc`.
- `wrangler.jsonc`: `run_worker_first: ["/api/*"]` and SPA fallback.

If installed, use the `app-shell` skill for PWA plumbing, and `ui-concept`, then `house-style`, for the look.
