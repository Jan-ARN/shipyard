# Security baseline (shipyard)

Defaults for every personal tool. Changing one needs a reason written in the spec.

- Untrusted input (HTTP bodies, query strings, DB rows, localStorage, WebSocket messages, files, LLM output) is parsed with a schema at the boundary. Nothing is trusted because "only I use it".
- Auth: sessions expire in days, not months. Rate-limit login. Compare secrets in constant time. Prefer passkeys over passwords where the platform allows.
- Every web app ships a CSP and security headers from the first commit. No inline scripts.
- Local tools bind to `127.0.0.1` and check `Host` and `Origin` on every write.
- Secrets live in env or the platform's secret store, never in the repo, logs, error messages or client bundles.
- Dependencies: pin exact versions, keep `min-release-age=7` and `ignore-scripts=true` in `.npmrc`, prefer zero or few dependencies.
- CI: pin actions to a commit SHA, give the workflow token the least permissions it needs.
- Anything that calls an LLM treats model output as untrusted input and limits what the model can trigger (prompt injection, excessive agency). An agent gets at most two of: untrusted input, private data, the power to act or send outward (Rule of Two).
- A package name suggested by an agent is checked in the registry before it is installed; invented names get registered by attackers.
- A change that deletes a test, weakens an assertion, or touches the lockfile or CI config says why in the commit.
- Errors fail closed: a failed auth or permission check denies.
