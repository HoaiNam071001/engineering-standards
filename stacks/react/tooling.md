# react: Tooling

Mở rộng từ [javascript/tooling.md](../javascript/tooling.md) và [typescript/tooling.md](../typescript/tooling.md).

## Khởi tạo

```bash
pnpm create vite my-app --template react-ts
pnpm add @tanstack/react-query react-router zod react-hook-form @hookform/resolvers zustand clsx tailwind-merge
pnpm add -D eslint-plugin-react eslint-plugin-react-hooks eslint-plugin-jsx-a11y \
  @testing-library/react @testing-library/user-event @testing-library/jest-dom jsdom msw \
  vite-tsconfig-paths @playwright/test prettier-plugin-tailwindcss
```

## ESLint: thêm vào config TS

```js
// eslint.config.js (trích, thêm vào mảng config của typescript/tooling.md)
import react from 'eslint-plugin-react';
import reactHooks from 'eslint-plugin-react-hooks';
import jsxA11y from 'eslint-plugin-jsx-a11y';

export default tseslint.config(
  // ...config TS
  {
    files: ['**/*.{jsx,tsx}'],
    ...react.configs.flat.recommended,
    ...react.configs.flat['jsx-runtime'],
    settings: { react: { version: 'detect' } },
  },
  // Tên preset thay đổi theo phiên bản plugin; kiểm tra README của eslint-plugin-react-hooks
  reactHooks.configs['recommended-latest'],
  jsxA11y.flatConfigs.recommended,
  {
    rules: {
      'react/prop-types': 'off',
      'react/jsx-no-useless-fragment': 'error',
      'react/self-closing-comp': 'error',
      'react/jsx-boolean-value': ['error', 'never'],
      'react/no-array-index-key': 'warn',
      'react/button-has-type': 'error',
      // Chia nhỏ component (xem components.md)
      'react/no-multi-comp': ['warn', { ignoreStateless: true }],
      'react/jsx-max-depth': ['warn', { max: 6 }],
      // Ép ranh giới feature (xem architecture/frontend.md)
      'import-x/no-restricted-paths': ['error', {
        zones: [
          { target: './src/features', from: './src/app' },
          { target: ['./src/components', './src/hooks', './src/lib', './src/utils', './src/types',
            './src/constants'],
            from: ['./src/features', './src/app'] },
          // lặp lại cho mỗi feature, hoặc dùng eslint-plugin-boundaries
          { target: './src/features/orders', from: './src/features', except: ['./orders'] },
        ],
      }],
    },
  },
);
```

Giới hạn riêng cho file component (chặt hơn file `.ts` thường):

```js
{
  files: ['**/*.tsx'],
  rules: { 'max-lines': ['error', { max: 250, skipBlankLines: true, skipComments: true }] },
},
```

> Với nhiều feature, cân nhắc `eslint-plugin-boundaries` để khai báo luật một lần thay vì liệt kê từng feature.

## `vite.config.ts`

```ts
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vitest/config';
import tsconfigPaths from 'vite-tsconfig-paths';

export default defineConfig({
  plugins: [react(), tsconfigPaths()],
  test: {
    environment: 'jsdom',
    globals: true,
    setupFiles: ['./src/testing/setup-tests.ts'],
    css: false,
  },
});
```

`src/testing/setup-tests.ts`
```ts
import '@testing-library/jest-dom/vitest';
import { afterAll, afterEach, beforeAll } from 'vitest';
import { server } from './mocks/server';

beforeAll(() => server.listen({ onUnhandledRequest: 'error' }));
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
```

## Prettier

```json
{ "plugins": ["prettier-plugin-tailwindcss"] }
```
(gộp vào `.prettierrc` chung)

## E2E: Playwright

```bash
pnpm exec playwright install --with-deps
```

```json
{ "scripts": { "test:e2e": "playwright test" } }
```

Chỉ viết E2E cho luồng quan trọng (đăng nhập, checkout). Chạy trong CI ở job riêng.
