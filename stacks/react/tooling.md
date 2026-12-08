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
import playwright from 'eslint-plugin-playwright';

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
      // Gộp mọi pattern import bị cấm vào MỘT chỗ (khai báo lại sẽ ghi đè config JS gốc)
      'no-restricted-imports': ['error', { patterns: [
        { group: ['../*'],
          message: 'Không import bằng "../". Dùng "@/..." hoặc "./" nếu cùng thư mục.' },
        { group: ['@/features/*/*'],
          message: 'Không import sâu vào feature khác. Import từ "@/features/<tên>" (file index.ts). Trong cùng feature dùng "./". Xem architecture/frontend.md' },
      ] }],
      // Không hardcode màu trong class Tailwind (bg-[#fff], text-[#1a2b3c]): dùng token
      'no-restricted-syntax': ['error',
        { selector: 'Literal[value=/\\[#[0-9a-fA-F]{3,8}\\]/]',
          message: 'Không dùng mã màu hex trong class. Dùng token (bg-primary, text-muted-foreground). Xem stacks/react/styling.md' },
        { selector: 'TemplateElement[value.raw=/\\[#[0-9a-fA-F]{3,8}\\]/]',
          message: 'Không dùng mã màu hex trong class. Dùng token. Xem stacks/react/styling.md' },
      ],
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

> Với nhiều feature, cân nhắc `eslint-plugin-boundaries` để khai báo luật một lần thay vì liệt kê từng feature. Pattern `@/features/*/*` ở trên đã chặn phần lớn trường hợp import sâu mà không cần liệt kê.

Vite dùng `import.meta.env` thay vì `process.env`; chặn đọc trực tiếp ngoài `config/env.ts` bằng thêm một selector vào `no-restricted-syntax` ở trên:

```js
{ selector: "MemberExpression[object.type='MetaProperty'][property.name='env']",
  message: 'Không đọc import.meta.env trực tiếp. Import { env } from "@/config/env".' },
```
(và tắt cho `**/config/env.*`)

Lint cho test E2E:

```js
{
  files: ['e2e/**', 'tests/e2e/**'],
  ...playwright.configs['flat/recommended'],
  rules: {
    ...playwright.configs['flat/recommended'].rules,
    'playwright/no-focused-test': 'error',
    'playwright/no-skipped-test': 'warn',
  },
},
```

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

### Đăng nhập một lần, dùng lại phiên

Không đăng nhập qua UI trong từng test (chậm, dễ flaky). Một project `setup` đăng nhập rồi lưu phiên vào file; các test khác dùng lại:

```ts
// e2e/auth.setup.ts
import { test as setup, expect } from '@playwright/test';

const authFile = 'playwright/.auth/user.json';      // thêm playwright/.auth vào .gitignore

setup('authenticate', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Email').fill(process.env.E2E_USER_EMAIL!);
  await page.getByLabel('Mật khẩu').fill(process.env.E2E_USER_PASSWORD!);
  await page.getByRole('button', { name: 'Đăng nhập' }).click();
  await expect(page.getByRole('navigation')).toBeVisible();
  await page.context().storageState({ path: authFile });
});
```

```ts
// playwright.config.ts (trích)
projects: [
  { name: 'setup', testMatch: /.*\.setup\.ts/ },
  { name: 'chromium', use: { ...devices['Desktop Chrome'], storageState: 'playwright/.auth/user.json' },
    dependencies: ['setup'] },
],
```

Tài khoản E2E là tài khoản test riêng, thông tin lấy từ secret của CI.

### Smoke test: mở mọi trang

Một test duy nhất đi qua danh sách route (lấy từ sitemap hoặc file route), kiểm tra mỗi trang mở được, không có lỗi console, có tiêu đề. Rẻ mà bắt được lỗi "trang trắng" sau khi refactor:

```ts
// e2e/smoke.spec.ts
import { ROUTES } from '@/constants/routes';

for (const path of Object.values(ROUTES).filter((p) => !p.includes(':'))) {
  test(`smoke: ${path} renders without errors`, async ({ page }) => {
    const errors: string[] = [];
    page.on('pageerror', (e) => errors.push(e.message));
    await page.goto(path);
    await expect(page.locator('h1').first()).toBeVisible();
    expect(errors).toEqual([]);
  });
}
```

### Visual regression (tuỳ chọn)

Chỉ cần khi có **design system riêng** hoặc UI mà lỗi hiển thị gây thiệt hại lớn.

- Playwright `await expect(page).toHaveScreenshot()` cho trang hoặc component quan trọng; hoặc Chromatic nếu dùng Storybook.
- Chụp trong **Docker cố định** (cùng font, cùng hệ điều hành) để ảnh không lệch giữa máy dev và CI.
- Ẩn phần thay đổi theo thời gian (`mask`: ngày giờ, avatar ngẫu nhiên); tắt animation.
- Ảnh thay đổi phải được xem trong review như snapshot ([core/testing.md](../../core/testing.md#snapshot-test)).
