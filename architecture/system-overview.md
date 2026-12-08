# Kiến trúc hệ thống tổng thể

## Sơ đồ tham chiếu (web app điển hình)

```
                ┌─────────────┐
   Người dùng → │  CDN / WAF  │  (Cloudflare, CloudFront): cache static, chặn tấn công
                └──────┬──────┘
          ┌────────────┴────────────┐
          ▼                         ▼
   ┌──────────────┐         ┌───────────────┐
   │  Frontend    │  HTTPS  │  Backend API  │  (Node.js: NestJS / Express)
   │ React/Next.js│ ──────► │  REST/JSON    │
   └──────────────┘         └───┬───┬───┬───┘
                                │   │   │
              ┌─────────────────┘   │   └──────────────────┐
              ▼                     ▼                      ▼
       ┌────────────┐        ┌────────────┐         ┌──────────────┐
       │ PostgreSQL │        │   Redis    │         │ Queue/Worker │  (BullMQ, SQS)
       │ (dữ liệu   │        │ (cache,    │         │ việc nền:    │
       │  chính)    │        │  session,  │         │ email, xuất  │
       └────────────┘        │  rate-limit)│        │ file, webhook│
                             └────────────┘         └──────────────┘
       Object storage (S3/R2) cho file upload · Observability: log, metrics, tracing
```

## Các lớp và trách nhiệm

| Lớp | Trách nhiệm | Không được làm |
|---|---|---|
| **Frontend** | Hiển thị, tương tác, validate để UX tốt | Chứa logic nghiệp vụ quyết định (giá, quyền), giữ secret |
| **Backend API** | Logic nghiệp vụ, phân quyền, validate cuối cùng, điều phối dữ liệu | Render UI, phụ thuộc vào chi tiết của FE |
| **Database** | Lưu trữ bền vững, ràng buộc toàn vẹn (FK, unique, not null) | Chứa logic nghiệp vụ phức tạp trong stored procedure (trừ khi có lý do rõ) |
| **Cache** | Tăng tốc đọc, lưu dữ liệu tạm | Là nguồn sự thật duy nhất |
| **Queue/Worker** | Việc chậm, việc cần retry, việc không cần trả kết quả ngay | Việc mà user phải chờ kết quả đồng bộ |

## Chọn mô hình theo quy mô

| Quy mô | Mô hình khuyến nghị |
|---|---|
| MVP, 1–3 dev, cần ra nhanh | **Next.js full-stack** (Server Actions / Route Handlers) + PostgreSQL (Prisma/Drizzle) |
| Sản phẩm thật, 3–10 dev, có mobile hoặc nhiều client | **FE (React/Next.js) + BE riêng (NestJS)**, **monorepo**, modular monolith |
| Nhiều team, domain lớn, cần scale độc lập | Modular monolith trước; tách **microservice** cho module có lý do rõ ràng (tải, team, công nghệ) |

> ⚠️ Microservices giải quyết bài toán **tổ chức nhiều team**, không phải bài toán code. Đừng bắt đầu bằng microservices.

> ⚠️ Tương tự với **microfrontend** (Module Federation, single-spa): mặc định **không dùng**. Chỉ cân nhắc khi có nhiều team FE độc lập cần deploy riêng phần của mình trên cùng một ứng dụng. Với một team, feature-based + monorepo ([frontend.md](frontend.md), [monorepo.md](monorepo.md)) đã đủ tách biệt mà không phải trả giá về bundle trùng lặp, phiên bản thư viện lệch nhau và trải nghiệm không đồng nhất.

## Giao tiếp giữa các thành phần

| Kiểu | Khi nào | Công cụ |
|---|---|---|
| REST/JSON đồng bộ | Mặc định FE ↔ BE | Xem [api-design.md](api-design.md) |
| Type-safe RPC | FE và BE cùng TS, cùng monorepo, không có client bên thứ 3 | tRPC, ts-rest, hoặc OpenAPI + generate client |
| Bất đồng bộ (queue) | Việc nền, retry, giảm tải | BullMQ (Redis), SQS, RabbitMQ |
| Event / pub-sub | Module/service khác cần phản ứng với sự kiện | Domain event trong monolith; Kafka/SNS khi tách service |
| Realtime | Chat, thông báo, cập nhật live | WebSocket (Socket.IO), SSE |

## Môi trường

`local` → `dev` → `staging` → `production`

- Cấu hình qua biến môi trường, validate khi khởi động (fail fast nếu thiếu).
- `staging` giống `production` nhất có thể.
- Migration DB chạy tự động trong pipeline deploy, luôn tương thích ngược ít nhất 1 phiên bản (deploy không downtime).

## Observability (bắt buộc cho production)

- **Logs**: structured JSON, có `requestId` xuyên suốt FE → BE → worker.
- **Metrics**: latency (p50/p95/p99), error rate, throughput cho mỗi endpoint.
- **Tracing**: OpenTelemetry.
- **Error tracking**: Sentry (FE + BE).
- **Health check**: `GET /health` (liveness) và `GET /health/ready` (readiness: DB, Redis OK).
- **Synthetic monitoring** (giám sát từ bên ngoài): một dịch vụ bên ngoài (Checkly, Better Stack, UptimeRobot, Grafana Synthetic) cứ vài phút gọi `/health` **và** chạy 1–2 luồng chính (đăng nhập, xem trang sản phẩm) qua đúng domain người dùng dùng. Bắt được lỗi DNS, chứng chỉ hết hạn, CDN, những thứ metric bên trong không thấy.
- **Runbook** cho mỗi service: xem [process/incidents.md](../process/incidents.md#5-runbook).
