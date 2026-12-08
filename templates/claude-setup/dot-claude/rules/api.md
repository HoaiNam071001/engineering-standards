---
paths:
  - "src/modules/**/*.controller.ts"
  - "src/modules/**/dto/**/*.ts"
  - "src/app/api/**/route.ts"
  - "src/**/actions.ts"
---

# API rules (engineering-standards/architecture/api-design.md)

- Validate body/query/params bằng schema `.strict()`; query param số dùng `z.coerce`.
- Kiểm tra xác thực + quyền + quyền sở hữu tài nguyên trước khi xử lý.
- Controller / route handler mỏng: gọi service, không chứa nghiệp vụ, không gọi DB trực tiếp.
- Trả response DTO, không trả entity ORM; không lộ field nhạy cảm.
- Lỗi: ném `AppError` có `code`; định dạng `{ error: { code, message, details, requestId } }`.
- Danh sách luôn phân trang (`pageSize` tối đa 100).
- Thay đổi hợp đồng API → cập nhật OpenAPI / `packages/contracts`; breaking change → version mới.
