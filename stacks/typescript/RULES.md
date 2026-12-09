# TypeScript hard rules

Digest of `stacks/typescript/`. Full: `{{STANDARDS_DIR}}/stacks/typescript/`.

- tsconfig: `strict: true` + `noUncheckedIndexedAccess`. Do not loosen it to silence an error.
- Never `any`: use `unknown`, then narrow.
- No `as` casts to force a type that was not checked; no casual non-null `!`.
- Data from outside (API, form, env, storage) → validate with Zod; derive types with `z.infer`.
- No `enum`: use a string-literal union or `as const`.
- `type` over `interface` unless declaration merging is needed; no `I` prefix, no `Type` suffix.
- Explicit return types on exported / public functions.
- `import type` (or inline `type`) for type-only imports.
- Switch over a union must be exhaustive (`never` check).
- Never `@ts-ignore`; `@ts-expect-error` only with a reason and as a last resort.
- Handle every Promise (`no-floating-promises`).
