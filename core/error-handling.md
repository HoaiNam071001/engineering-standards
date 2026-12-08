# Xử lý lỗi & Logging

## Phân loại lỗi

| Loại | Ví dụ | Cách xử lý |
|---|---|---|
| **Lỗi nghiệp vụ / vận hành** (operational) | Input sai, không tìm thấy, hết quyền, timeout mạng | Dự đoán được → xử lý, trả về thông báo rõ ràng cho client |
| **Lỗi lập trình** (programmer error) | `undefined is not a function`, sai logic | Không "nuốt" lỗi → log đầy đủ, để crash/alert, sửa code |

## Quy tắc

1. **Không bao giờ nuốt lỗi.** `catch (e) {}` trống là cấm.
   ```ts
   // ❌
   try { await save(); } catch (e) {}

   // ✅
   try {
     await save();
   } catch (error) {
     logger.error({ err: error, orderId }, 'Failed to save order');
     throw error;
   }
   ```
2. **Chỉ `catch` khi bạn thực sự xử lý được** (retry, fallback, chuyển đổi lỗi, thêm context). Không thì để lỗi bay lên.
3. **Throw `Error` object (hoặc class kế thừa), không throw string**, để giữ stack trace.
4. **Dùng class lỗi riêng** cho lỗi nghiệp vụ, kèm `code` máy đọc được:
   ```ts
   export class AppError extends Error {
     constructor(
       public readonly code: string,
       message: string,
       public readonly statusCode = 400,
       options?: { cause?: unknown },
     ) {
       super(message, options);
       this.name = new.target.name;
     }
   }

   export class NotFoundError extends AppError {
     constructor(resource: string, id: string) {
       super('NOT_FOUND', `${resource} ${id} not found`, 404);
     }
   }
   ```
5. **Giữ nguyên nhân gốc** khi bọc lỗi: `new AppError('PAYMENT_FAILED', '...', 502, { cause: err })`.
6. **Xử lý lỗi tập trung** ở một chỗ (error middleware, error boundary), không rải `try/catch` khắp nơi.
7. **Không lộ thông tin nội bộ ra client**: không trả stack trace hay câu SQL; chỉ trả `code` + message thân thiện.
8. **Validate ở biên** (request, env, dữ liệu từ bên ngoài) bằng schema (ví dụ Zod), rồi tin tưởng dữ liệu bên trong.

## Logging

- Dùng **structured logging** (JSON), ví dụ `pino`. Không dùng `console.log` trong code production.
- Mỗi log có: `level`, `message`, `timestamp`, `requestId`/`traceId`, và context liên quan.
- **Ghi log ra stdout/stderr**, không để app tự ghi file hay tự xoay vòng file log. Việc gom, lưu và tìm kiếm log là của hạ tầng (Docker/Kubernetes, CloudWatch, Loki, Datadog...). Cảnh báo cũng đi qua hệ thống alerting, app không tự gửi Slack/SMS.
- **Truyền mã tương quan (correlation id)** xuyên suốt: nhận `traceparent`/`x-request-id` từ request vào (hoặc tạo mới), gắn vào mọi log, **chuyển tiếp** trong header khi gọi service khác và trong metadata của message gửi vào queue. Consumer đọc lại mã đó để log cùng một chuỗi. Dùng OpenTelemetry thì việc này phần lớn được làm tự động.
- Log kèm `userId`/`tenantId` để tra cứu theo người dùng, **không kèm** email, số điện thoại hay dữ liệu cá nhân khác.
- Log level:

| Level | Khi nào |
|---|---|
| `error` | Lỗi cần người can thiệp |
| `warn` | Bất thường nhưng hệ thống vẫn chạy (retry, fallback) |
| `info` | Sự kiện nghiệp vụ quan trọng (user đăng ký, đơn hàng tạo) |
| `debug` | Chi tiết để debug, tắt ở production |

- **KHÔNG log**: mật khẩu, token, số thẻ, OTP, thông tin cá nhân nhạy cảm. Cấu hình redact ở logger.
- Message log là câu cố định; dữ liệu thay đổi để trong field:
  ```ts
  // ❌ khó search, khó group
  logger.info(`User ${id} placed order ${orderId}`);
  // ✅
  logger.info({ userId: id, orderId }, 'Order placed');
  ```
