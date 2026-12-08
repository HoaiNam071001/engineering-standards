# Kiến trúc

Kiến trúc dùng chung cho các dự án web JS/TS. Chọn mức phù hợp với quy mô, **đừng dùng kiến trúc to cho bài toán nhỏ**.

| File | Nội dung |
|---|---|
| [system-overview.md](system-overview.md) | Bức tranh tổng thể: FE, BE, DB, các lớp hạ tầng; chọn mô hình theo quy mô |
| [frontend.md](frontend.md) | Kiến trúc Frontend: feature-based, quản lý state, gọi API |
| [backend.md](backend.md) | Kiến trúc Backend: Layered → Clean/Hexagonal, modular monolith |
| [api-design.md](api-design.md) | Chuẩn thiết kế REST API: URL, status code, lỗi, phân trang, versioning |
| [database.md](database.md) | Đặt tên, kiểu dữ liệu, ràng buộc, index, migration an toàn, soft delete |
| [caching.md](caching.md) | Các tầng cache, chiến lược, cache key, invalidation |
| [monorepo.md](monorepo.md) | Tổ chức monorepo, chia sẻ code (types, schema, UI) giữa FE và BE |
| [adr/](adr/) | Architecture Decision Records: ghi lại quyết định kiến trúc |

## Nguyên tắc kiến trúc chung

1. **Tổ chức theo nghiệp vụ (feature/module), không theo loại kỹ thuật.**
   `orders/`, `users/` tốt hơn `controllers/`, `services/` ở cấp cao nhất.
2. **Phụ thuộc một chiều.** Lớp ngoài (UI, HTTP, DB) phụ thuộc vào lớp trong (nghiệp vụ), không ngược lại.
3. **Ranh giới module rõ ràng.** Module chỉ giao tiếp qua public API (`index.ts`), không import sâu vào file nội bộ của module khác.
4. **Bắt đầu đơn giản, tách khi đau.** Monolith có module rõ ràng → modular monolith → (nếu thật cần) microservices.
5. **Quyết định quan trọng phải ghi ADR.** Đổi DB, đổi framework, thêm message queue... → viết ADR.
6. **Tự động ép ranh giới.** Dùng ESLint (`import/no-restricted-paths`, `boundaries`) hoặc `dependency-cruiser` thay vì chỉ dặn miệng.
