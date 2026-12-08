# nextjs: Tooling

Mở rộng từ [react/tooling.md](../react/tooling.md).

## Khởi tạo

```bash
pnpm create next-app@latest my-app --typescript --eslint --tailwind --app --src-dir --import-alias "@/*"
pnpm add zod server-only @tanstack/react-query react-hook-form @hookform/resolvers
```

## ESLint

Thêm preset của Next.js vào config chung:

```js
// eslint.config.js (trích)
import nextPlugin from '@next/eslint-plugin-next';

export default tseslint.config(
  // ...config TS + React
  {
    plugins: { '@next/next': nextPlugin },
    rules: {
      ...nextPlugin.configs.recommended.rules,
      ...nextPlugin.configs['core-web-vitals'].rules,
    },
  },
  {
    // Next.js yêu cầu default export ở các file này
    files: [
      'src/app/**/{page,layout,loading,error,not-found,global-error,template,default}.tsx',
      'src/middleware.ts', 'src/proxy.ts', 'next.config.ts',
    ],
    rules: { 'import-x/no-default-export': 'off' },
  },
);
```

> `create-next-app` sinh sẵn `eslint.config.mjs`; hãy merge các rule từ [typescript/tooling.md](../typescript/tooling.md) vào đó.

## Biến môi trường

```ts
// src/config/env.ts
import { z } from 'zod';

const clientSchema = z.object({
  NEXT_PUBLIC_APP_URL: z.string().url(),
});

export const clientEnv = clientSchema.parse({
  NEXT_PUBLIC_APP_URL: process.env.NEXT_PUBLIC_APP_URL, // phải viết rõ từng biến để Next.js inline
});
```

```ts
// src/config/server-env.ts
import 'server-only';
import { z } from 'zod';

const serverSchema = z.object({
  DATABASE_URL: z.string().url(),
  AUTH_SECRET: z.string().min(32),
});

export const serverEnv = serverSchema.parse(process.env);
```

Hoặc dùng [`@t3-oss/env-nextjs`](https://env.t3.gg/).

## Test

- **Unit/Component**: Vitest + Testing Library (cấu hình như [react](../react/tooling.md)), dùng `@vitejs/plugin-react`. Async Server Component khó unit test → test qua E2E.
- **E2E**: Playwright, `webServer` chạy `pnpm build && pnpm start`.

```ts
// playwright.config.ts (trích)
export default defineConfig({
  webServer: { command: 'pnpm build && pnpm start', url: 'http://localhost:3000', reuseExistingServer: !process.env.CI },
  use: { baseURL: 'http://localhost:3000' },
});
```

## `next.config.ts`: security headers

```ts
import type { NextConfig } from 'next';

const securityHeaders = [
  { key: 'X-Content-Type-Options', value: 'nosniff' },
  { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
  { key: 'X-Frame-Options', value: 'DENY' },
  { key: 'Strict-Transport-Security', value: 'max-age=63072000; includeSubDomains; preload' },
];

const nextConfig: NextConfig = {
  poweredByHeader: false,
  async headers() {
    return [{ source: '/:path*', headers: securityHeaders }];
  },
};

export default nextConfig;
```
