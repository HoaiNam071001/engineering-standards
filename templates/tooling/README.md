# Tooling template (TypeScript / JS projects)

Copied into a project by `scripts/setup-ai.sh <project> --tooling` (never overwrites existing files).

| File | Purpose |
|---|---|
| `.editorconfig`, `.prettierrc` | Formatting |
| `eslint.config.js` | Lint: size limits, no-any, no-enum, no `../` imports, no raw `process.env`, import order/cycles |
| `tsconfig.json` | Strict TS base (frontend defaults; for Node backend see `stacks/typescript/tooling.md`) |
| `commitlint.config.js`, `.husky/*` | Conventional Commits + pre-commit |
| `.vscode/extensions.json` | Recommended editor extensions |

Packages to install (pnpm shown; adapt to your package manager):

```bash
pnpm add -D typescript typescript-eslint eslint @eslint/js globals eslint-config-prettier \
  eslint-plugin-import-x @eslint-community/eslint-plugin-eslint-comments @vitest/eslint-plugin \
  prettier husky lint-staged @commitlint/cli @commitlint/config-conventional vitest
pnpm exec husky init   # then keep the provided .husky/pre-commit and .husky/commit-msg
```

Add to `package.json`:

```json
{
  "scripts": {
    "lint": "eslint . --max-warnings 0",
    "typecheck": "tsc --noEmit",
    "format": "prettier --write .",
    "format:check": "prettier --check .",
    "verify:quick": "pnpm typecheck && pnpm lint",
    "verify": "pnpm verify:quick && pnpm test --run"
  },
  "lint-staged": {
    "*.{js,jsx,ts,tsx,mjs,cjs}": ["eslint --fix", "prettier --write"],
    "*.{json,md,yml,yaml,css,scss}": ["prettier --write"]
  }
}
```

Details and rationale: `stacks/javascript/tooling.md`, `stacks/typescript/tooling.md`.
For React / Next.js / Node add the stack-specific plugins from `stacks/<stack>/tooling.md`.
