# Stacks

Mỗi folder là chuẩn riêng cho một stack. Một dự án thường dùng **nhiều stack chồng lên nhau**:

| Loại dự án | Đọc các stack |
|---|---|
| React SPA | [javascript](javascript/) → [typescript](typescript/) → [react](react/) |
| Next.js | [javascript](javascript/) → [typescript](typescript/) → [react](react/) → [nextjs](nextjs/) |
| Backend Node.js | [javascript](javascript/) → [typescript](typescript/) → [nodejs](nodejs/) |
| Backend Go | [go](go/) |
| Monorepo FE + BE | tất cả ở trên + [architecture/monorepo.md](../architecture/monorepo.md) |

Mỗi stack có cùng bộ file:

| File | Nội dung |
|---|---|
| `README.md` | Phạm vi, stack phụ thuộc, checklist nhanh, nguồn |
| `coding-style.md` | Quy tắc viết code |
| `project-structure.md` | Cấu trúc thư mục |
| `tooling.md` | Cấu hình lint / format / test / CI |

Thêm stack mới: `./scripts/new-stack.sh <tên>` (xem [CONTRIBUTING.md](../CONTRIBUTING.md)).
