# Monorepo & chia sẻ code FE ↔ BE

Khi FE và BE cùng dùng TypeScript, monorepo giúp **dùng chung type, schema validate, hằng số**, giúp FE và BE không bao giờ lệch hợp đồng API.

## Công cụ

- **pnpm workspaces** (quản lý package) + **Turborepo** (chạy task có cache, chỉ build cái thay đổi).
- Thay thế: Nx (nhiều tính năng hơn, nặng hơn).

## Cấu trúc

```
my-product/
├── apps/
│   ├── web/              # Next.js / React: frontend
│   ├── admin/            # (tuỳ chọn) trang quản trị
│   ├── api/              # NestJS / Express: backend
│   └── worker/           # (tuỳ chọn) background jobs
├── packages/
│   ├── contracts/        # ⭐ Zod schema + type cho request/response API, error codes
│   ├── ui/               # Component dùng chung giữa web & admin
│   ├── utils/            # Hàm thuần dùng chung (format tiền, ngày...)
│   ├── eslint-config/    # Cấu hình ESLint dùng chung
│   └── tsconfig/         # tsconfig base dùng chung
├── package.json
├── pnpm-workspace.yaml
├── turbo.json
└── .github/workflows/
```

## Luật phụ thuộc

```
apps/*  ──►  packages/*
packages/ui        ──► packages/utils
packages/contracts ──► (chỉ zod)
```

- `apps` **không import lẫn nhau**.
- `packages` **không import** từ `apps`.
- `packages/contracts` **không chứa** code chạy server hay code UI; chỉ schema, type, hằng số. FE và BE cùng import được.

## Ví dụ `packages/contracts`

```ts
// packages/contracts/src/orders.ts
import { z } from 'zod';

export const createOrderSchema = z.object({
  items: z.array(z.object({
    productId: z.string(),
    quantity: z.number().int().positive(),
  })).min(1),
  voucherCode: z.string().optional(),
});
export type CreateOrderInput = z.infer<typeof createOrderSchema>;

export const orderSchema = z.object({
  id: z.string(),
  status: z.enum(['AWAITING_PAYMENT', 'PAID', 'SHIPPED', 'CANCELLED']),
  total: z.object({ amount: z.number().int(), currency: z.literal('VND') }),
  createdAt: z.string().datetime(),
});
export type Order = z.infer<typeof orderSchema>;
```

- **BE** dùng `createOrderSchema` để validate body.
- **FE** dùng cùng schema đó trong React Hook Form (`zodResolver`) và dùng type `Order` khi gọi API.
- Đổi hợp đồng → TypeScript báo lỗi ở cả FE và BE ngay lúc build.

## `turbo.json` cơ bản

```json
{
  "$schema": "https://turbo.build/schema.json",
  "tasks": {
    "build": { "dependsOn": ["^build"], "outputs": ["dist/**", ".next/**", "!.next/cache/**"] },
    "lint": { "dependsOn": ["^build"] },
    "typecheck": { "dependsOn": ["^build"] },
    "test": { "dependsOn": ["^build"] },
    "dev": { "cache": false, "persistent": true }
  }
}
```

## Khi nào KHÔNG cần monorepo

- FE và BE khác ngôn ngữ (ví dụ BE Go/Java) → dùng **OpenAPI** làm hợp đồng, generate client TS cho FE (`openapi-typescript`, `orval`).
- Một app duy nhất (ví dụ Next.js full-stack) → một repo thường là đủ.
