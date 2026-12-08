# nodejs: Coding Style

Áp dụng **thêm vào** [typescript/coding-style.md](../typescript/coding-style.md). Kiến trúc tầng xem [architecture/backend.md](../../architecture/backend.md).

## 1. Controller mỏng

```ts
// ❌ nghiệp vụ trong controller
@Post(':id/cancel')
async cancel(@Param('id') id: string, @CurrentUser() user: User) {
  const order = await this.prisma.order.findUnique({ where: { id } });
  if (order.status !== 'AWAITING_PAYMENT') throw new BadRequestException();
  await this.prisma.order.update({ where: { id }, data: { status: 'CANCELLED' } });
  await this.mailer.send(...);
}

// ✅ controller chỉ nhận → gọi → trả
@Post(':id/cancel')
async cancel(@Param('id') id: string, @CurrentUser() user: AuthUser): Promise<OrderResponseDto> {
  const order = await this.ordersService.cancel({ orderId: id, userId: user.id });
  return OrderResponseDto.from(order);
}
```

## 2. Service: nghiệp vụ, không biết HTTP

- Không import `Request`, `Response`, `HttpException` trong service. Ném **lỗi nghiệp vụ** (`OrderNotCancellableError`), error filter sẽ map sang HTTP status.
- Một public method = một use case, tên là động từ nghiệp vụ: `placeOrder`, `cancel`, `refund`.
- Thao tác ghi nhiều bảng → **transaction**:

```ts
await this.db.$transaction(async (tx) => {
  await this.ordersRepo.updateStatus(tx, orderId, 'CANCELLED');
  await this.inventoryRepo.restock(tx, order.items);
});
```

## 3. Repository: chỉ truy cập dữ liệu

- Không chứa if/else nghiệp vụ.
- Chỉ `select` field cần thiết; không trả nguyên row có field nhạy cảm ra ngoài module.
- Tránh N+1: dùng `include`/join hoặc batch query.

## 4. DTO & validate

- Input: schema Zod (hoặc class-validator) cho **body, query, params**. Từ chối field lạ (`.strict()`).
- Output: **response DTO** riêng, không trả entity ORM trực tiếp (tránh lộ `passwordHash`, `deletedAt`...).
- Query param luôn là string → dùng `z.coerce.number()` để parse số.

```ts
export const listOrdersQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(100).default(20),
  status: orderStatusSchema.optional(),
}).strict();
```

## 5. Lỗi

- Theo [core/error-handling.md](../../core/error-handling.md): class `AppError` có `code` + `statusCode`.
- **Một** exception filter / error middleware toàn cục chuyển mọi lỗi thành định dạng chuẩn; lỗi không xác định → `500 INTERNAL_ERROR` + log đầy đủ.
- Bắt `unhandledRejection` và `uncaughtException`: log rồi **thoát process** (để orchestrator khởi động lại), không cố chạy tiếp.

## 6. Config

```ts
// src/config/env.ts
const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']),
  PORT: z.coerce.number().default(3000),
  DATABASE_URL: z.string().url(),
  REDIS_URL: z.string().url(),
  JWT_SECRET: z.string().min(32),
});
export const env = envSchema.parse(process.env); // crash ngay khi khởi động nếu thiếu
```

- Chỉ file config đọc `process.env`; mọi nơi khác import `env` (hoặc inject `ConfigService`).

## 7. Async & hiệu năng

- Không dùng API đồng bộ chặn event loop trong request (`fs.readFileSync`, `crypto.pbkdf2Sync`, JSON khổng lồ).
- Việc CPU nặng (xử lý ảnh, PDF, báo cáo lớn) → queue + worker, hoặc `worker_threads`.
- Gọi service ngoài: luôn có **timeout** (`AbortSignal.timeout(5000)`), retry có backoff cho lỗi tạm thời, circuit breaker nếu cần.
- Dùng stream cho file/dữ liệu lớn.
- Phân trang **mọi** endpoint danh sách; giới hạn `pageSize` tối đa.

## 8. Logging

- `pino` (`nestjs-pino`), JSON, có `requestId` cho mỗi request (header `x-request-id` hoặc sinh mới).
- Redact: `req.headers.authorization`, `password`, `token`, `*.cardNumber`...
- Log `info` ở sự kiện nghiệp vụ, không log mọi hàm.

## 9. Bảo mật (riêng BE)

Ngoài [core/security.md](../../core/security.md):
- `helmet`, CORS whitelist, rate limit (`@nestjs/throttler`).
- Giới hạn kích thước body (`1mb` mặc định); file upload kiểm tra MIME + kích thước, lưu ở object storage, không lưu trên disk server.
- Kiểm tra quyền sở hữu tài nguyên trong service (chống IDOR).
- Chạy container bằng user không phải root.

## 10. Graceful shutdown

```ts
// NestJS
app.enableShutdownHooks();

// Express
process.on('SIGTERM', async () => {
  server.close();
  await Promise.all([db.$disconnect(), redis.quit(), queue.close()]);
  process.exit(0);
});
```

## 11. NestJS riêng

- Mỗi module tự chứa: `orders.module.ts` export service cần chia sẻ, không export repository.
- Dùng DI qua constructor; không `new` service thủ công.
- Guard cho auth/role, Interceptor cho log/transform, Pipe cho validate, Filter cho lỗi; đúng chỗ, không trộn.
- Tránh circular dependency giữa module (`forwardRef` là dấu hiệu thiết kế sai → dùng event).
