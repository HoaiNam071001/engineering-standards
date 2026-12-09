# JavaScript hard rules

Digest of `stacks/javascript/`. Full: `{{STANDARDS_DIR}}/stacks/javascript/`.

- `const` by default, `let` only when reassigned, never `var`. Compare with `===` / `!==`.
- `async/await`, not `.then()` chains. Never leave a floating Promise: `await` it or handle it.
- ES Modules; prefer named exports over default (except where a framework requires default).
- Do not mutate parameters; use spread / `structuredClone`.
- `?.` and `??` for null handling, not `&&` / `||`.
- No nested ternaries, no implicit coercion, always braces for `if`/`for`.
- No `console.log` in committed code (`warn`/`error` allowed); use the logger.
- No `../` imports; use the `@/` alias (or `./` within the same folder).
- Every `eslint-disable` needs a reason: `// eslint-disable-next-line rule -- reason`.
- Prettier + ESLint run in pre-commit and CI; `eslint --max-warnings 0`.
