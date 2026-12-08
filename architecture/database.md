# Database (PostgreSQL)

Bổ sung cho phần "Dữ liệu" ở [backend.md](backend.md#dữ-liệu).

## 1. Đặt tên

| Đối tượng | Quy ước | Ví dụ |
|---|---|---|
| Bảng | `snake_case`, **số nhiều** | `orders`, `order_items` |
| Cột | `snake_case`, số ít | `customer_id`, `total_amount` |
| Khoá chính | `id` | `id` |
| Khoá ngoại | `<bảng số ít>_id` | `order_id`, `created_by_user_id` |
| Boolean | `is_`/`has_` | `is_active`, `has_paid` |
| Thời điểm | `<động từ>_at` (`timestamptz`) | `created_at`, `paid_at`, `deleted_at` |
| Ngày (không giờ) | `<tên>_date` (`date`) | `birth_date` |
| Bảng nối N-N | `<bảng a>_<bảng b>` theo alphabet | `product_tags` |
| Index | `idx_<bảng>_<cột>` | `idx_orders_customer_id` |
| Unique | `uq_<bảng>_<cột>` | `uq_users_email` |
| Foreign key | `fk_<bảng>_<cột>` | `fk_order_items_order_id` |
| Check | `ck_<bảng>_<mô tả>` | `ck_orders_total_non_negative` |

Không dùng từ khoá SQL làm tên (`user`, `order`, `group`); dùng số nhiều giúp tránh được.

## 2. Cột chuẩn cho mọi bảng

```sql
id          uuid primary key default uuidv7(),  -- hoặc bigint identity; UUID v7 sắp xếp theo thời gian
created_at  timestamptz not null default now(),
updated_at  timestamptz not null default now()
-- tuỳ chọn:
deleted_at  timestamptz,      -- soft delete
created_by  uuid,             -- audit
version     integer not null default 0  -- optimistic locking
```

> `uuidv7()` có sẵn từ PostgreSQL 18; bản cũ hơn sinh UUID v7 ở tầng ứng dụng.

## 3. Kiểu dữ liệu

| Dữ liệu | Kiểu | Không dùng |
|---|---|---|
| Tiền | `bigint` (đơn vị nhỏ nhất) hoặc `numeric(19,4)` | `float`, `real`, `money` |
| Thời điểm | `timestamptz` | `timestamp` (không múi giờ) |
| Chuỗi | `text` (+ check độ dài nếu cần) | `varchar(255)` theo thói quen |
| Trạng thái | `text` + `CHECK (status IN (...))` hoặc enum của ORM | số nguyên khó hiểu (`status = 3`) |
| Dữ liệu linh hoạt | `jsonb` (có kiểm soát) | `json`, nhét mọi thứ vào JSON thay vì cột |

## 4. Ràng buộc: để DB bảo vệ dữ liệu

- `NOT NULL` mặc định; chỉ cho phép null khi null có nghĩa.
- Khoá ngoại cho mọi quan hệ; chọn `ON DELETE` có chủ đích (`RESTRICT` mặc định, `CASCADE` chỉ cho dữ liệu con thực sự phụ thuộc).
- `UNIQUE` cho dữ liệu nghiệp vụ không được trùng (email, mã đơn). Với soft delete: unique có điều kiện `WHERE deleted_at IS NULL`.
- `CHECK` cho quy tắc đơn giản (số lượng > 0, tổng ≥ 0).

## 5. Index

Tạo index cho:
- Cột khoá ngoại (PostgreSQL **không** tự tạo).
- Cột thường dùng trong `WHERE`, `JOIN`, `ORDER BY` của query hay chạy.
- Index nhiều cột theo thứ tự: cột lọc bằng `=` trước, cột khoảng/sắp xếp sau (`(customer_id, created_at DESC)`).
- Partial index cho tập con hay truy vấn (`WHERE deleted_at IS NULL`, `WHERE status = 'PENDING'`).

Không tạo index thừa (mỗi index làm chậm ghi). Kiểm tra bằng `EXPLAIN (ANALYZE, BUFFERS)` với dữ liệu gần thật.

## 6. Migration an toàn (không downtime)

Theo mô hình **expand → migrate → contract**, mỗi bước một lần deploy:

| Thay đổi | ❌ Nguy hiểm | ✅ An toàn |
|---|---|---|
| Đổi tên cột | `RENAME COLUMN` trong 1 lần | Thêm cột mới → ghi cả 2 → backfill → đọc cột mới → xoá cột cũ |
| Thêm cột `NOT NULL` | Thêm thẳng trên bảng lớn | Thêm nullable → backfill theo lô → thêm `NOT NULL` |
| Tạo index bảng lớn | `CREATE INDEX` (khoá ghi) | `CREATE INDEX CONCURRENTLY` |
| Xoá cột | Xoá ngay khi code còn đọc | Bỏ code đọc/ghi trước, deploy, rồi mới xoá cột |
| Backfill dữ liệu lớn | Một `UPDATE` cả bảng | Chạy theo lô (vd 1.000 dòng) trong job riêng |

Quy tắc:
- Migration commit vào repo, chạy tự động trong pipeline, **không sửa DB bằng tay**.
- Migration đã chạy trên môi trường dùng chung thì **không sửa**, chỉ tạo migration mới.
- Tách migration đổi **schema** và migration đổi **dữ liệu**.
- Migration có rủi ro (xoá dữ liệu, bảng lớn) → ghi rõ trong PR, có kế hoạch rollback, chạy thử trên bản sao dữ liệu.

## 7. Soft delete & audit

- Soft delete (`deleted_at`) cho dữ liệu nghiệp vụ cần khôi phục hoặc giữ lịch sử (đơn hàng, khách hàng). Mọi query mặc định lọc `deleted_at IS NULL` (cấu hình ở ORM/repository).
- Dữ liệu cá nhân khi người dùng yêu cầu xoá → xoá thật hoặc ẩn danh hoá theo quy định pháp luật.
- Bảng quan trọng (thanh toán, phân quyền) → bảng audit log riêng: ai, làm gì, khi nào, giá trị trước/sau.

## 8. Truy vấn

- Không `SELECT *` trong code ứng dụng; chọn cột cần thiết.
- Tránh N+1; phân trang mọi danh sách; dùng keyset/cursor pagination cho bảng lớn.
- Transaction ngắn; không gọi HTTP bên ngoài trong transaction.
- Cạnh tranh ghi (tồn kho, số dư) → `SELECT ... FOR UPDATE` hoặc optimistic locking (`version`), hoặc cập nhật nguyên tử (`UPDATE ... SET stock = stock - 1 WHERE stock > 0`).

## 9. Seed data

- `prisma/seed.ts` (hoặc tương đương) tạo dữ liệu tối thiểu cho dev: tài khoản admin, danh mục mẫu.
- Seed **idempotent** (chạy nhiều lần không trùng). Không dùng dữ liệu production thật làm seed.

## 10. Quyền truy cập: tối thiểu

- **Mỗi ứng dụng một user DB riêng**, chỉ có quyền trên schema của nó. Không dùng superuser (`postgres`) hay owner của DB để chạy app.
- Tách user theo việc:

| User | Quyền | Dùng cho |
|---|---|---|
| `app_migrator` | DDL (tạo/sửa bảng) | Chỉ bước migration trong pipeline |
| `app_rw` | `SELECT, INSERT, UPDATE, DELETE` | Ứng dụng lúc chạy |
| `app_ro` | `SELECT` (có thể chỉ trên view) | Báo cáo, BI, **MCP cho AI** (xem [ai/mcp.md](../ai/mcp.md)) |

- Mật khẩu DB nằm trong secret manager, xoay vòng định kỳ; ưu tiên xác thực qua IAM nếu nền tảng hỗ trợ.
- DB không mở ra internet; chỉ app trong cùng mạng riêng truy cập được. Người cần truy cập production đi qua bastion/VPN và có ghi log.

## 11. Backup & khôi phục

Backup chưa từng được khôi phục thử thì coi như **không có backup**.

- **Tự động** hằng ngày + bật **PITR** (point-in-time recovery: khôi phục về một thời điểm bất kỳ, nhờ lưu WAL). DB managed (RDS, Cloud SQL, Neon, Supabase) đều có, chỉ cần bật và đặt thời hạn.
- **Mã hoá** và lưu ở **nơi khác** với DB chính (khác region hoặc khác tài khoản cloud), để sự cố tài khoản hay region không mất cả hai.
- **Thời hạn giữ** rõ ràng (ví dụ 7–35 ngày cho PITR, bản tháng giữ lâu hơn nếu nghiệp vụ yêu cầu).
- **Diễn tập khôi phục định kỳ** (ví dụ mỗi quý): khôi phục ra một DB tạm, chạy kiểm tra cơ bản, ghi lại **thời gian khôi phục thực tế** và so với mục tiêu.
- Ghi mục tiêu vào runbook: **RPO** (chấp nhận mất tối đa bao nhiêu phút dữ liệu) và **RTO** (cần chạy lại sau bao lâu).
- Trước migration rủi ro cao: tạo snapshot thủ công.
