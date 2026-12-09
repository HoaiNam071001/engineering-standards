# Core hard rules

Digest of `core/*.md` and `architecture/*.md`. Apply to every stack. Full rationale: `{{STANDARDS_DIR}}/core/`.

## Size and structure
- File ≤ 300 lines, component ≤ 250, function ≤ 50, params ≤ 4 (more → object), nesting ≤ 3. Hitting a limit → split by responsibility, do not suppress the rule.
- One responsibility per file. A name that needs "and" (`validateAndSave`) is two functions.
- Used in one place → keep next to it. Used by 2+ features → move to shared. UI repeated a 2nd time → extract a component now.
- Shared code contains no feature business logic and no `if (feature === ...)`.
- Search for an existing shared component/hook/util BEFORE writing a new one.

## No hardcoding
- Numbers, durations, routes, endpoints, storage keys, statuses, error codes, user-facing text, colors → named constants, `ROUTES`, i18n, design tokens.
- Read env only through one validated config module, never `process.env` scattered.

## Errors and logging
- Never swallow errors (`catch {}`). Handle once: either return/throw with context, or log, not both.
- Throw typed errors with a stable `code`. User-facing messages never leak internals.
- No `console.log` in committed code; use the logger. Never log secrets or PII.

## Security
- Validate all external input at the boundary (body, query, params, headers, env, storage) with a schema.
- Every endpoint/action checks authentication AND authorization AND resource ownership.
- No secrets in code, logs or client bundles. Parameterized queries only.

## Data
- Money: integer minor units or decimal, never float. Time: store UTC, convert at the edge.
- User-visible strings go through i18n; never build sentences by concatenation.

## Testing and done
- Test behavior through the public API. Bug fix → write the failing test first.
- Mock only external boundaries. No fixed `sleep`; wait on a condition.
- Not "done" until lint, typecheck and the relevant tests pass. If something was not run, say which.

## Git
- Conventional Commits: `type(scope): subject`. Small PRs; refactors in separate PRs.

## Working with AI
- Lint error → fix the code. Never disable the rule, add `eslint-disable` / `@ts-ignore` (exception: ask first, give the reason).
- Search by grep/symbol, read only the needed lines. Skip `node_modules/`, `dist/`, `.next/`, lockfiles, generated files.
- Do not invent business content or data. Missing information → ask.
- Before reporting done, re-check for `TODO`, placeholders, empty sections, or a description promising more than was done.
