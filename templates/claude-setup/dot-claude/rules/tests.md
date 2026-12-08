---
paths:
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - "**/*.spec.ts"
  - "e2e/**"
  - "test/**"
---

# Test rules (engineering-standards/core/testing.md)

- Test hành vi qua public API; không test chi tiết implementation.
- AAA; tên test "khi … thì …"; mỗi test độc lập.
- Dữ liệu từ factory; không copy-paste object lớn.
- Chỉ mock ranh giới bên ngoài; HTTP mock bằng MSW; thời gian bằng fake timer.
- Không `sleep` cố định; chờ theo điều kiện.
- React: query theo role/label (`getByRole`), không theo class/test-id trừ khi bất khả kháng.
- Snapshot chỉ cho output nhỏ, ổn định; không `-u` hàng loạt.
- Chạy hẹp: `pnpm vitest run <file>`.
