# nextjs: Cấu trúc dự án

Nguyên tắc: **`app/` chỉ để routing**: file trong `app/` mỏng, chủ yếu import và ghép từ `features/`.

```
my-next-app/
├── src/
│   ├── app/
│   │   ├── (marketing)/              # route group: layout cho trang public
│   │   │   ├── layout.tsx
│   │   │   └── page.tsx              # trang chủ
│   │   ├── (dashboard)/
│   │   │   ├── layout.tsx            # kiểm tra session, sidebar
│   │   │   └── orders/
│   │   │       ├── page.tsx
│   │   │       ├── loading.tsx
│   │   │       ├── error.tsx
│   │   │       └── [id]/page.tsx
│   │   ├── api/
│   │   │   └── webhooks/payment/route.ts
│   │   ├── layout.tsx                # root layout, providers
│   │   ├── not-found.tsx
│   │   └── global-error.tsx
│   │
│   ├── features/
│   │   └── orders/
│   │       ├── components/           # Server & Client components của feature
│   │       ├── server/               # 'server-only'
│   │       │   ├── queries.ts        # đọc dữ liệu (DAL), có kiểm tra auth
│   │       │   ├── actions.ts        # Server Actions (nơi DUY NHẤT có 'use server')
│   │       │   ├── tags.ts           # cache tag của feature
│   │       │   └── service.ts        # nghiệp vụ (nếu full-stack)
│   │       ├── api/                  # (tuỳ chọn) hook TanStack Query cho client
│   │       ├── schemas.ts            # Zod schema (dùng cả client & server)
│   │       ├── types.ts
│   │       └── index.ts
│   │
│   ├── components/ui/
│   ├── hooks/
│   ├── lib/
│   │   ├── db.ts                     # Prisma/Drizzle client ('server-only')
│   │   ├── auth.ts                   # requireSession()...
│   │   └── utils.ts
│   ├── constants/                    # routes.ts, storage-keys.ts... (xem core/code-organization.md)
│   ├── config/
│   │   ├── env.ts                    # env public (NEXT_PUBLIC_*)
│   │   └── server-env.ts             # secret, 'server-only'
│   ├── middleware.ts                 # (hoặc proxy.ts tuỳ phiên bản)
│   └── testing/
├── prisma/ hoặc drizzle/             # schema + migrations (nếu full-stack)
├── public/
├── e2e/
├── next.config.ts
└── ...
```

## Quy tắc

- `page.tsx` thường **dưới ~30 dòng**: lấy params, gọi query, render component từ feature.
- `features/<x>/server/` luôn có `import 'server-only'` ở đầu file (trừ `actions.ts` dùng `'use server'`).
- Feature không import lẫn nhau (giống [react](../react/project-structure.md)).
- **Khi nào tách BE riêng (NestJS)?** Khi có nhiều client (mobile, đối tác), nghiệp vụ nặng, worker/queue phức tạp, hoặc team BE riêng → xem [architecture/system-overview.md](../../architecture/system-overview.md#chọn-mô-hình-theo-quy-mô). Khi đó `features/<x>/server/` chỉ còn gọi API của BE.
