# javascript: Tooling

Cấu hình **nền** cho mọi dự án JS/TS. Các stack khác (typescript, react, nextjs, nodejs) mở rộng từ đây.

| Mục đích | Công cụ |
|---|---|
| Package manager | **pnpm** (hoặc npm, thống nhất trong dự án; commit lockfile) |
| Node version | `.nvmrc` + `"engines"` trong `package.json` (dùng bản **LTS**) |
| Lint | **ESLint** (flat config `eslint.config.js`); hoặc **Oxlint** (xem bên dưới) |
| Format | **Prettier** |
| Git hooks | **Husky** + **lint-staged** |
| Commit message | **commitlint** (Conventional Commits) |
| Test | **Vitest** (hoặc Jest nếu framework yêu cầu) |
| Dependency update | **Renovate** hoặc Dependabot |

## Cài đặt

```bash
pnpm add -D eslint @eslint/js globals eslint-config-prettier eslint-plugin-import-x \
  prettier husky lint-staged @commitlint/cli @commitlint/config-conventional vitest
pnpm exec husky init
```

## `.prettierrc`

```json
{
  "semi": true,
  "singleQuote": true,
  "trailingComma": "all",
  "printWidth": 100,
  "tabWidth": 2,
  "arrowParens": "always",
  "endOfLine": "lf"
}
```

## `eslint.config.js` (JS thuần)

```js
import js from '@eslint/js';
import globals from 'globals';
import importX from 'eslint-plugin-import-x';
import prettier from 'eslint-config-prettier';

export default [
  { ignores: ['dist/', 'build/', 'coverage/', '.next/', 'node_modules/'] },
  js.configs.recommended,
  importX.flatConfigs.recommended,
  {
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
      globals: { ...globals.node, ...globals.browser },
    },
    rules: {
      'no-var': 'error',
      'prefer-const': 'error',
      eqeqeq: ['error', 'always', { null: 'ignore' }],
      'no-console': ['warn', { allow: ['warn', 'error'] }],
      'no-param-reassign': ['error', { props: true }],
      'no-nested-ternary': 'error',
      'prefer-template': 'error',
      'object-shorthand': 'error',
      'no-implicit-coercion': 'error',
      curly: ['error', 'all'],
      complexity: ['warn', 10],
      'max-depth': ['warn', 3],
      'max-params': ['warn', 3],
      // Giới hạn kích thước (xem core/code-organization.md)
      'max-lines': ['error', { max: 300, skipBlankLines: true, skipComments: true }],
      'max-lines-per-function': ['warn', { max: 50, skipBlankLines: true, skipComments: true }],
      'no-magic-numbers': ['warn', {
        ignore: [-1, 0, 1, 2, 100], ignoreArrayIndexes: true, ignoreDefaultValues: true,
      }],
      'import-x/no-default-export': 'warn',
      'import-x/no-cycle': 'error',
      'import-x/order': ['error', {
        groups: ['builtin', 'external', 'internal', 'parent', 'sibling', 'index'],
        'newlines-between': 'always',
        alphabetize: { order: 'asc' },
      }],
    },
  },
  {
    // Ngoại lệ giới hạn kích thước & magic number
    files: ['**/*.test.*', '**/*.spec.*', '**/*.config.*', '**/constants/**', '**/*.constants.*',
      '**/constants.{js,ts}', '**/migrations/**', '**/i18n/**', '**/locales/**'],
    rules: { 'max-lines': 'off', 'max-lines-per-function': 'off', 'no-magic-numbers': 'off' },
  },
  prettier, // luôn để cuối: tắt các rule xung đột với Prettier
];
```

## Lựa chọn thay thế: Oxlint

[Oxlint](https://oxc.rs/docs/guide/usage/linter) viết bằng Rust, nhanh hơn ESLint nhiều lần, cấu hình bằng `.oxlintrc.json`. Hợp với dự án nhỏ, prototype, hoặc khi lint đang làm chậm pre-commit/CI.

| | ESLint | Oxlint |
|---|---|---|
| Tốc độ | Chậm hơn trên repo lớn | Rất nhanh |
| Hệ sinh thái plugin | Đầy đủ (import boundaries, a11y, Next.js, Tailwind...) | Đang mở rộng; đã có các rule phổ biến của react, typescript, import, jsx-a11y |
| Rule cần type (`no-floating-promises`...) | Có (typescript-eslint) | Có ở chế độ type-aware (cần cài thêm) |

Quy tắc chọn:
- **Mặc định: ESLint** với cấu hình trong bộ chuẩn, vì cần các rule ép ranh giới module và rule giới hạn kích thước.
- Dùng Oxlint thì **bật tương đương** các rule quan trọng của bộ chuẩn (`max-lines`, `no-console`, `eqeqeq`, `react/rules-of-hooks`, `jsx-a11y`...). Rule nào Oxlint chưa có thì chạy thêm ESLint chỉ với những rule đó (`eslint-plugin-oxlint` giúp tắt các rule đã trùng).
- Không chạy cả hai với **cùng** bộ rule.

```json
{
  "$schema": "./node_modules/oxlint/configuration_schema.json",
  "plugins": ["react", "typescript", "import", "jsx-a11y", "oxc"],
  "categories": { "correctness": "error", "suspicious": "warn" },
  "rules": {
    "eqeqeq": "error",
    "no-console": ["warn", { "allow": ["warn", "error"] }],
    "max-lines": ["error", { "max": 300, "skipBlankLines": true, "skipComments": true }],
    "react/rules-of-hooks": "error",
    "react/only-export-components": ["warn", { "allowConstantExport": true }],
    "typescript/no-explicit-any": "error"
  }
}
```

> Tên rule và plugin của Oxlint thay đổi theo phiên bản; kiểm tra tài liệu Oxlint khi áp dụng.

## Git hooks

`.husky/pre-commit`
```sh
pnpm exec lint-staged
```

`.husky/commit-msg`
```sh
pnpm exec commitlint --edit "$1"
```

`package.json`
```json
{
  "lint-staged": {
    "*.{js,jsx,ts,tsx,mjs,cjs}": ["eslint --fix", "prettier --write"],
    "*.{json,md,yml,yaml,css,scss}": ["prettier --write"]
  }
}
```

`commitlint.config.js`
```js
export default { extends: ['@commitlint/config-conventional'] };
```

## CI: `.github/workflows/ci.yml`

```yaml
name: CI
on:
  pull_request:
  push:
    branches: [main]

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
      - uses: actions/setup-node@v4
        with:
          node-version-file: .nvmrc
          cache: pnpm
      - run: pnpm install --frozen-lockfile
      - run: pnpm format:check
      - run: pnpm lint
      - run: pnpm run --if-present typecheck
      - run: pnpm test
      - run: pnpm run --if-present build
```

> Kiểm tra phiên bản mới nhất của các action và package khi áp dụng.

## VS Code: `.vscode/extensions.json`

```json
{
  "recommendations": ["dbaeumer.vscode-eslint", "esbenp.prettier-vscode", "editorconfig.editorconfig"]
}
```
