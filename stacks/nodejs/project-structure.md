# nodejs: Cấu trúc dự án

Theo [architecture/backend.md](../../architecture/backend.md): chia theo **module nghiệp vụ**, mặc định kiến trúc Layered; module phức tạp nâng lên Clean/Hexagonal.

## NestJS (khuyến nghị)

```
my-api/
├── src/
│   ├── main.ts                     # bootstrap: helmet, CORS, pipes, filters, shutdown hooks
│   ├── app.module.ts
│   │
│   ├── modules/
│   │   ├── orders/
│   │   │   ├── orders.module.ts
│   │   │   ├── orders.controller.ts
│   │   │   ├── orders.service.ts
│   │   │   ├── orders.repository.ts
│   │   │   ├── dto/
│   │   │   │   ├── create-order.dto.ts
│   │   │   │   ├── list-orders.query.ts
│   │   │   │   └── order.response.dto.ts
│   │   │   ├── orders.constants.ts     # giới hạn, trạng thái, mã lỗi của module
│   │   │   ├── orders.errors.ts
│   │   │   ├── orders.events.ts
│   │   │   ├── orders.service.test.ts
│   │   │   └── orders.controller.e2e.test.ts
│   │   ├── users/
│   │   ├── auth/
│   │   └── notifications/          # lắng nghe event, gửi email/SMS
│   │
│   ├── common/                     # cross-cutting, KHÔNG chứa nghiệp vụ
│   │   ├── errors/                 # AppError, NotFoundError...
│   │   ├── filters/                # global exception filter
│   │   ├── guards/                 # AuthGuard, RolesGuard
│   │   ├── interceptors/
│   │   ├── decorators/             # @CurrentUser()...
│   │   └── pagination/
│   │
│   ├── infrastructure/             # kết nối hạ tầng dùng chung
│   │   ├── database/               # PrismaService / Drizzle client
│   │   ├── cache/
│   │   ├── queue/
│   │   └── mail/
│   │
│   ├── constants/                  # hằng số toàn app (pagination, time, headers...)
│   ├── config/
│   │   └── env.ts
│   ├── health/
│   │   └── health.controller.ts
│   └── worker.ts                   # entry cho background worker (nếu có)
│
├── prisma/                         # schema.prisma + migrations/
├── test/                           # setup test, factories, Testcontainers
├── Dockerfile
├── docker-compose.yml              # postgres, redis cho local
└── ...
```

## Express / Fastify (service nhỏ)

```
src/
├── app.ts                  # tạo app, gắn middleware, routes, error handler
├── server.ts               # listen + graceful shutdown
├── modules/
│   └── orders/
│       ├── orders.routes.ts       # router + validate middleware
│       ├── orders.controller.ts
│       ├── orders.service.ts
│       ├── orders.repository.ts
│       ├── orders.schemas.ts      # Zod
│       └── orders.service.test.ts
├── middlewares/            # auth, request-id, error-handler, validate
├── lib/                    # db, logger, redis
├── config/env.ts
└── errors/
```

## Module dùng Clean/Hexagonal

Khi một module có nghiệp vụ phức tạp, đổi riêng module đó sang cấu trúc:

```
modules/payments/
├── domain/
├── application/
│   └── ports/
├── infrastructure/
└── presentation/
```

Chi tiết tại [architecture/backend.md](../../architecture/backend.md#mức-2-clean--hexagonal).

## Quy tắc

- Module **không import repository / file nội bộ** của module khác; chỉ dùng service được export qua `*.module.ts` (NestJS) hoặc `index.ts`.
- `common/` và `infrastructure/` **không import** từ `modules/`.
- Tên file: `<tên>.<loại>.ts` (`orders.service.ts`, `create-order.dto.ts`), giúp tìm kiếm và lọc theo loại dễ dàng.
- Test e2e của API đặt `*.e2e.test.ts`, chạy với DB thật.
