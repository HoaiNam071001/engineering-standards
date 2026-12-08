---
paths:
  - "prisma/schema.prisma"
  - "prisma/migrations/**"
  - "**/migrations/**"
  - "drizzle/**"
---

# Database & migration rules (engineering-standards/architecture/database.md)

- Không sửa migration đã commit; luôn tạo migration mới.
- Thay đổi theo expand → migrate → contract: đổi tên cột / thêm NOT NULL / xoá cột phải chia nhiều bước, mỗi bước một lần deploy.
- Bảng `snake_case` số nhiều; cột `snake_case`; thời điểm `timestamptz` tên `*_at`; tiền `bigint`/`numeric`, không float.
- Khoá ngoại có index; `CREATE INDEX CONCURRENTLY` cho bảng lớn.
- Tách migration đổi schema và migration đổi dữ liệu; backfill theo lô.
- Migration xoá dữ liệu / bảng lớn → ghi rủi ro + kế hoạch rollback trong mô tả PR và hỏi người dùng trước.
