# typescript: Tooling

Mở rộng từ [javascript/tooling.md](../javascript/tooling.md).

## `tsconfig.json` base (strict)

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "lib": ["ES2023"],
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "verbatimModuleSyntax": true,
    "esModuleInterop": true,
    "skipLibCheck": true,

    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "exactOptionalPropertyTypes": false,
    "forceConsistentCasingInFileNames": true,

    "baseUrl": ".",
    "paths": { "@/*": ["./src/*"] }
  },
  "include": ["src"],
  "exclude": ["node_modules", "dist"]
}
```

Ghi chú:
- **Frontend (Vite/Next.js)**: thêm `"lib": ["ES2023", "DOM", "DOM.Iterable"]`, `"jsx": "react-jsx"` (Next.js tự cấu hình `"jsx": "preserve"`), `"noEmit": true`.
- **Backend Node.js** chạy ESM trực tiếp bằng `tsc`: dùng `"module": "NodeNext"`, `"moduleResolution": "NodeNext"`. Nếu build bằng bundler (`tsup`, SWC, NestJS CLI) thì giữ `Bundler` hoặc theo hướng dẫn của tool.
- NestJS cần thêm `"experimentalDecorators": true`, `"emitDecoratorMetadata": true` và thường dùng `"module": "CommonJS"`. Xem [nodejs/tooling.md](../nodejs/tooling.md).

## typescript-eslint

```bash
pnpm add -D typescript typescript-eslint
```

```js
// eslint.config.js
import js from '@eslint/js';
import tseslint from 'typescript-eslint';
import importX from 'eslint-plugin-import-x';
import prettier from 'eslint-config-prettier';

export default tseslint.config(
  { ignores: ['dist/', 'build/', 'coverage/', '.next/', 'node_modules/'] },
  js.configs.recommended,
  ...tseslint.configs.strictTypeChecked,
  ...tseslint.configs.stylisticTypeChecked,
  importX.flatConfigs.recommended,
  importX.flatConfigs.typescript,
  {
    languageOptions: {
      parserOptions: { projectService: true, tsconfigRootDir: import.meta.dirname },
    },
    rules: {
      // từ javascript/tooling.md
      'no-console': ['warn', { allow: ['warn', 'error'] }],
      'no-param-reassign': ['error', { props: true }],
      'no-nested-ternary': 'error',
      eqeqeq: ['error', 'always', { null: 'ignore' }],
      curly: ['error', 'all'],
      complexity: ['warn', 10],
      'max-depth': ['warn', 3],
      'max-params': ['warn', 3],
      'max-lines': ['error', { max: 300, skipBlankLines: true, skipComments: true }],
      'max-lines-per-function': ['warn', { max: 50, skipBlankLines: true, skipComments: true }],
      '@typescript-eslint/no-magic-numbers': ['warn', {
        ignore: [-1, 0, 1, 2, 100],
        ignoreEnums: true, ignoreNumericLiteralTypes: true, ignoreReadonlyClassProperties: true,
        ignoreTypeIndexes: true, ignoreArrayIndexes: true, ignoreDefaultValues: true,
      }],
      'import-x/no-cycle': 'error',
      'import-x/no-default-export': 'warn',

      // riêng TS
      '@typescript-eslint/no-explicit-any': 'error',
      '@typescript-eslint/consistent-type-definitions': ['error', 'type'],
      '@typescript-eslint/consistent-type-imports': ['error', { fixStyle: 'inline-type-imports' }],
      '@typescript-eslint/explicit-module-boundary-types': 'warn',
      '@typescript-eslint/no-floating-promises': 'error',
      '@typescript-eslint/no-misused-promises': 'error',
      '@typescript-eslint/switch-exhaustiveness-check': 'error',
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_', varsIgnorePattern: '^_' }],
      '@typescript-eslint/naming-convention': [
        'error',
        { selector: 'typeLike', format: ['PascalCase'] },
        { selector: 'interface', format: ['PascalCase'], custom: { regex: '^I[A-Z]', match: false } },
      ],
      'no-restricted-syntax': ['error', { selector: 'TSEnumDeclaration', message: 'Dùng union literal hoặc `as const` thay cho enum.' }],
    },
  },
  {
    files: ['**/*.js', '**/*.mjs', '**/*.cjs'],
    ...tseslint.configs.disableTypeChecked,
  },
  {
    // Ngoại lệ giới hạn kích thước & magic number (xem core/code-organization.md)
    files: ['**/*.test.*', '**/*.spec.*', '**/*.config.*', '**/constants/**', '**/*.constants.*',
      '**/constants.ts', '**/migrations/**', '**/i18n/**', '**/locales/**'],
    rules: {
      'max-lines': 'off',
      'max-lines-per-function': 'off',
      '@typescript-eslint/no-magic-numbers': 'off',
    },
  },
  prettier,
);
```

## Script

```json
{ "scripts": { "typecheck": "tsc --noEmit" } }
```

`typecheck` phải chạy trong CI (đã có trong workflow ở [javascript/tooling.md](../javascript/tooling.md#ci-githubworkflowsciyml)).

## Tuỳ chọn: `ts-reset`

[`@total-typescript/ts-reset`](https://github.com/total-typescript/ts-reset) sửa một số type mặc định quá lỏng của TypeScript, ví dụ `JSON.parse` và `response.json()` trả `unknown` thay vì `any`, `.filter(Boolean)` loại được `undefined` khỏi type.

```ts
// src/reset.d.ts
import '@total-typescript/ts-reset';
```

- Hợp với **ứng dụng**. **Không** dùng trong thư viện publish lên npm (nó đổi type global của người dùng thư viện).
- Bật trong dự án cũ sẽ lộ ra nhiều lỗi type (vốn là lỗi thật bị `any` che); sửa dần.

## Validate runtime

```bash
pnpm add zod
```

TypeScript chỉ kiểm tra lúc compile. Dữ liệu vào lúc runtime (API response, request body, env, localStorage) **phải** validate bằng Zod.
