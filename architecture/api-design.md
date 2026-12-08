# Chuẩn thiết kế REST API

Hợp đồng giữa FE và BE. Mọi API mới phải theo chuẩn này.

## URL

- Danh từ **số nhiều**, `kebab-case`, không động từ: `/orders`, `/order-items`.
- Phân cấp tối đa 2 mức: `/orders/{orderId}/items`.
- Hành động không phải CRUD → sub-resource động từ: `POST /orders/{id}/cancel`.
- Version trong URL: `/api/v1/...`. Chỉ tăng major version khi có breaking change.
  - API có **client bên ngoài** (app mobile, đối tác, API public): breaking change phải ra version mới và giữ version cũ trong thời gian thông báo trước.
  - API **chỉ phục vụ FE của chính mình và luôn deploy cùng lúc** (cùng monorepo, cùng pipeline): không cần `/v2`; đổi cả hai trong cùng PR. Vẫn tránh breaking change đột ngột nếu người dùng có thể đang mở tab cũ (thêm field mới trước, bỏ field cũ sau).

| Thao tác | Method | URL | Status thành công |
|---|---|---|---|
| Danh sách | `GET` | `/orders` | `200` |
| Chi tiết | `GET` | `/orders/{id}` | `200` |
| Tạo | `POST` | `/orders` | `201` + body là resource vừa tạo |
| Cập nhật một phần | `PATCH` | `/orders/{id}` | `200` |
| Thay thế toàn bộ | `PUT` | `/orders/{id}` | `200` |
| Xoá | `DELETE` | `/orders/{id}` | `204` |
| Hành động | `POST` | `/orders/{id}/cancel` | `200` hoặc `202` (xử lý bất đồng bộ) |

## JSON

- Field: `camelCase`.
- Thời gian: ISO 8601 UTC: `"2026-12-08T08:00:00Z"`.
- Tiền: số nguyên đơn vị nhỏ nhất + mã tiền tệ: `{ "amount": 150000, "currency": "VND" }`.
- Enum: chuỗi `UPPER_SNAKE_CASE`: `"status": "AWAITING_PAYMENT"`.
- ID: chuỗi (kể cả khi DB là số) để tránh mất chính xác ở JS.
- Không trả `null` lung tung: field không có thì bỏ qua hoặc ghi rõ trong schema.

## Response

**Một resource**: trả thẳng object, không bọc:
```json
{ "id": "ord_123", "status": "PAID", "total": { "amount": 150000, "currency": "VND" } }
```

**Danh sách có phân trang**:
```json
{
  "data": [ { "id": "ord_123" } ],
  "meta": { "page": 1, "pageSize": 20, "total": 135, "totalPages": 7 }
}
```

Với dữ liệu lớn hoặc realtime, dùng **cursor pagination**:
```json
{ "data": [ ], "meta": { "nextCursor": "eyJpZCI6...", "hasMore": true } }
```

## Query parameters

| Mục đích | Quy ước | Ví dụ |
|---|---|---|
| Phân trang | `page`, `pageSize` (max 100) hoặc `cursor`, `limit` | `?page=2&pageSize=20` |
| Sắp xếp | `sort`, dấu `-` là giảm dần | `?sort=-createdAt,name` |
| Lọc | tên field | `?status=PAID&customerId=cus_1` |
| Tìm kiếm | `q` | `?q=iphone` |
| Khoảng | `From`/`To` | `?createdFrom=2026-01-01&createdTo=2026-01-31` |

## Định dạng lỗi

Mọi lỗi trả về cùng một định dạng (lấy cảm hứng từ [RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)):

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Dữ liệu không hợp lệ",
    "details": [
      { "field": "email", "code": "INVALID_FORMAT", "message": "Email không đúng định dạng" }
    ],
    "requestId": "req_8f2a..."
  }
}
```

- `code`: máy đọc, FE dựa vào đây để xử lý/dịch. Ổn định, không đổi tuỳ tiện.
- `message`: người đọc, không chứa chi tiết kỹ thuật.
- `requestId`: để tra log.

| Status | Khi nào | `code` ví dụ |
|---|---|---|
| `400` | Request sai định dạng / validate thất bại | `VALIDATION_ERROR` |
| `401` | Chưa đăng nhập / token hết hạn | `UNAUTHENTICATED`, `TOKEN_EXPIRED` |
| `403` | Đã đăng nhập nhưng không có quyền | `FORBIDDEN` |
| `404` | Không tìm thấy (hoặc không có quyền xem, để không lộ sự tồn tại) | `ORDER_NOT_FOUND` |
| `409` | Xung đột trạng thái / trùng | `EMAIL_ALREADY_EXISTS`, `ORDER_ALREADY_PAID` |
| `422` | Đúng định dạng nhưng vi phạm quy tắc nghiệp vụ | `INSUFFICIENT_STOCK` |
| `429` | Quá giới hạn request | `RATE_LIMITED` |
| `500` | Lỗi server không mong đợi | `INTERNAL_ERROR` |

## Các quy tắc khác

- **Idempotency**: `POST` quan trọng (thanh toán, tạo đơn) nhận header `Idempotency-Key` để client retry an toàn.
- **Breaking change** = xoá/đổi tên field, đổi kiểu, đổi nghĩa, thêm field bắt buộc ở request. Thêm field mới ở response **không** phải breaking change → FE phải bỏ qua field lạ.
- **Tài liệu**: mọi API có OpenAPI spec (sinh tự động từ code: `@nestjs/swagger`, `zod-openapi`), publish ở `/docs` cho môi trường non-production.
- **Auth**: `Authorization: Bearer <token>` hoặc cookie `HttpOnly`. Không truyền token qua query string.
