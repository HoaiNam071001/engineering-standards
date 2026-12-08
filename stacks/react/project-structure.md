# react: Cấu trúc dự án (Vite SPA)

Theo mô hình feature-based ở [architecture/frontend.md](../../architecture/frontend.md).

```
my-app/
├── public/
├── src/
│   ├── app/
│   │   ├── routes/              # định nghĩa route, mỗi route ghép các feature lại
│   │   │   ├── orders/
│   │   │   │   ├── orders-page.tsx
│   │   │   │   └── order-detail-page.tsx
│   │   │   └── index.tsx
│   │   ├── provider.tsx         # QueryClientProvider, ThemeProvider, ErrorBoundary...
│   │   ├── router.tsx
│   │   └── main.tsx             # entry point
│   │
│   ├── features/
│   │   ├── orders/
│   │   │   ├── api/
│   │   │   │   ├── get-orders.ts        # hàm gọi API + useOrders()
│   │   │   │   └── cancel-order.ts      # + useCancelOrder()
│   │   │   ├── components/
│   │   │   │   ├── order-list.tsx
│   │   │   │   └── order-card.tsx
│   │   │   ├── hooks/
│   │   │   ├── types/
│   │   │   ├── utils/
│   │   │   ├── constants.ts             # hằng số riêng của feature
│   │   │   └── index.ts                 # public API của feature
│   │   └── auth/
│   │
│   ├── components/
│   │   ├── ui/                  # Button, Input, Modal... (shadcn/ui đặt ở đây)
│   │   └── layouts/             # MainLayout, AuthLayout
│   ├── hooks/                   # useDisclosure, useDebounce...
│   ├── lib/
│   │   ├── api-client.ts        # fetch/axios instance, interceptor, parse lỗi
│   │   ├── query-client.ts
│   │   └── utils.ts             # cn()
│   ├── stores/                  # Zustand store toàn cục (nếu có)
│   ├── types/
│   ├── utils/
│   ├── constants/               # routes.ts, storage-keys.ts, pagination.ts, time.ts...
│   ├── config/
│   │   └── env.ts               # validate import.meta.env bằng Zod
│   └── testing/                 # MSW handlers, test utils, mock data
│
├── e2e/                         # Playwright
├── index.html
├── vite.config.ts
└── ...                          # file cấu hình chung (xem javascript/project-structure.md)
```

## Quy tắc

- Tên file `kebab-case` (`order-card.tsx`), tên component trong file `PascalCase` (`OrderCard`).
- Feature **không import feature khác**. Trang (route) là nơi ghép nhiều feature.
- Feature chỉ export qua `index.ts`; bên ngoài không import đường dẫn sâu.
- Không phải feature nào cũng cần đủ các folder con; **chỉ tạo khi có nội dung**.
- Một feature quá lớn → tách thành nhiều feature nhỏ (`orders`, `order-tracking`), không lồng feature trong feature.

## `config/env.ts`

```ts
import { z } from 'zod';

const envSchema = z.object({
  VITE_API_URL: z.string().url(),
  VITE_SENTRY_DSN: z.string().optional(),
});

export const env = envSchema.parse(import.meta.env);
```

> Biến `VITE_*` bị đưa vào bundle, **ai cũng đọc được**. Không đặt secret ở đây.
