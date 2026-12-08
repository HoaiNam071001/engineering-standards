# Kiến trúc Backend

Áp dụng cho Node.js (NestJS / Express). Dựa trên [nodebestpractices](https://github.com/goldbergyoni/nodebestpractices) và [domain-driven-hexagon](https://github.com/Sairyss/domain-driven-hexagon).
Cấu trúc thư mục chi tiết: [stacks/nodejs/project-structure.md](../stacks/nodejs/project-structure.md).

## Chọn mức kiến trúc

| Mức | Khi nào | Đặc điểm |
|---|---|---|
| **1. Layered theo module** *(mặc định)* | Đa số dự án CRUD + nghiệp vụ vừa phải | `controller → service → repository`, gom theo module |
| **2. Clean / Hexagonal** | Nghiệp vụ phức tạp, nhiều quy tắc, cần test logic độc lập với DB/framework | Thêm tầng `domain` thuần, dùng port (interface) & adapter |
| **3. Modular monolith + domain event** | Nhiều team, nhiều domain | Module độc lập, giao tiếp qua public API/event, sẵn sàng tách service |

Bắt đầu ở mức 1. Nâng cấp **từng module** khi module đó phức tạp lên, không cần đổi cả hệ thống.

## Mức 1: Layered theo module

```
src/modules/orders/
├── orders.controller.ts   # HTTP: nhận request, validate DTO, gọi service, trả response
├── orders.service.ts      # Nghiệp vụ: quy tắc, điều phối, transaction
├── orders.repository.ts   # Truy cập dữ liệu: query DB, không chứa nghiệp vụ
├── dto/                   # Schema input/output (Zod / class-validator)
├── orders.types.ts
├── orders.module.ts       # (NestJS) khai báo DI
└── orders.service.test.ts
```

| Tầng | Được làm | Không được làm |
|---|---|---|
| **Controller** | Parse/validate request, gọi service, map sang response DTO, set status code | Chứa if/else nghiệp vụ, gọi DB trực tiếp |
| **Service** | Quy tắc nghiệp vụ, điều phối nhiều repository, quản lý transaction, phát event | Biết về `req`/`res`, HTTP status, cấu trúc SQL |
| **Repository** | Query DB, map row ↔ entity | Quyết định nghiệp vụ, gọi service khác |

## Mức 2: Clean / Hexagonal

```
src/modules/orders/
├── domain/                # TRÁI TIM, TS thuần, không import framework/ORM
│   ├── order.entity.ts    # Entity + quy tắc bất biến (vd: không huỷ đơn đã giao)
│   ├── order.errors.ts
│   └── order.events.ts
├── application/           # Use case: điều phối domain + port
│   ├── place-order.use-case.ts
│   └── ports/
│       ├── order.repository.port.ts   # interface
│       └── payment.gateway.port.ts    # interface
├── infrastructure/        # Adapter: implement port bằng công nghệ cụ thể
│   ├── order.prisma-repository.ts
│   └── stripe.payment-gateway.ts
└── presentation/          # Adapter vào: HTTP controller, queue consumer, CLI
    └── orders.controller.ts
```

Chiều phụ thuộc: `presentation → application → domain ← infrastructure`.
**`domain` không phụ thuộc vào ai.** Đổi Prisma sang Drizzle, hay Stripe sang VNPay, chỉ phải viết adapter mới.

## Giao tiếp giữa các module

- Module A chỉ gọi module B qua **service public** được export (`orders/index.ts`), không truy cập repository hay bảng DB của B.
- **Không join bảng của module khác** trong query. Cần dữ liệu thì gọi qua service của module đó.
- Tác vụ phụ (gửi email sau khi đặt hàng, cộng điểm thưởng) → **domain event**, không gọi thẳng:
  ```ts
  // orders.service.ts
  await this.events.emit(new OrderPlacedEvent(order.id, order.userId));
  // notifications module tự lắng nghe OrderPlacedEvent
  ```
- Event cần đảm bảo không mất (thanh toán, tồn kho) → **Outbox pattern**: lưu event vào bảng `outbox` trong cùng transaction, worker đọc và publish.

## Cross-cutting concerns (xử lý tập trung)

| Concern | Đặt ở đâu |
|---|---|
| Xác thực (authentication) | Middleware/Guard toàn cục |
| Phân quyền (authorization) | Guard theo route + kiểm tra quyền sở hữu trong service |
| Validate input | Pipe/middleware với schema (Zod) ở controller |
| Xử lý lỗi | Một error handler/exception filter toàn cục → định dạng lỗi chuẩn ([api-design.md](api-design.md#định-dạng-lỗi)) |
| Logging + requestId | Middleware gắn `requestId`, logger theo request (AsyncLocalStorage) |
| Config | Module config đọc & validate env một lần khi khởi động |
| Transaction | Ở tầng service/use case, không ở controller |

## Dữ liệu

- **Migration** quản lý bằng tool (Prisma Migrate, Drizzle Kit, TypeORM migrations), commit vào repo, không sửa DB bằng tay.
- Migration phải **tương thích ngược** (expand → migrate → contract) để deploy không downtime.
- Cột chuẩn: `id` (UUID v7 hoặc bigint), `created_at`, `updated_at`; xoá mềm `deleted_at` khi cần.
- Đặt index cho cột dùng trong `WHERE`, `JOIN`, `ORDER BY`. Kiểm tra `EXPLAIN` với query nặng.
- Tránh N+1: dùng `include`/join hoặc DataLoader.
- Tiền: lưu số nguyên (đơn vị nhỏ nhất) hoặc `DECIMAL`, **không dùng float**.
- Thời gian: lưu UTC (`timestamptz`), chuyển múi giờ ở FE.

## Việc nền (background jobs)

- Dùng queue (BullMQ) cho: gửi email/SMS, xử lý file, gọi webhook, báo cáo.
- Job phải **idempotent** (chạy lại không gây hậu quả kép) và có **retry với backoff**.
- Worker chạy process riêng, dùng chung code module với API.
