# Code ownership & branch protection

## 1. CODEOWNERS

File `.github/CODEOWNERS` tự động thêm reviewer phù hợp khi PR chạm vào phần code đó.

```
# Mặc định: tech lead review mọi thứ không khớp quy tắc bên dưới
*                               @org/tech-leads

# Frontend
/apps/web/                      @org/frontend
/packages/ui/                   @org/frontend

# Backend
/apps/api/                      @org/backend
/apps/api/src/modules/payments/ @org/backend @org/payments-owners

# Hợp đồng FE ↔ BE: cần cả hai bên
/packages/contracts/            @org/frontend @org/backend

# Hạ tầng & bảo mật
/.github/workflows/             @org/devops
/infra/                         @org/devops
/apps/api/prisma/migrations/    @org/backend @org/db-owners
```

Quy tắc:
- Dùng **team** (`@org/frontend`) thay vì cá nhân, để không phụ thuộc một người.
- Quy tắc sau ghi đè quy tắc trước → đặt quy tắc chung ở trên, cụ thể ở dưới.
- Phần nhạy cảm (thanh toán, phân quyền, migration, CI) **bắt buộc** có owner chuyên trách.
- Mỗi phần có ít nhất 2 người hiểu (tránh bus factor = 1).

## 2. Trách nhiệm của owner

- Review PR trong phạm vi trong vòng 1 ngày làm việc ([core/code-review.md](../core/code-review.md)).
- Giữ tài liệu, ADR của phần mình cập nhật.
- Theo dõi tech debt và cảnh báo (alert) của phần mình.

## 3. Branch protection

Cấu hình cho `main` (GitHub → Settings → Branches / Rulesets):

- [x] Bắt buộc Pull Request, không push thẳng
- [x] Bắt buộc ≥ 1 approve; **bắt buộc review của Code Owners**
- [x] Huỷ approve cũ khi có commit mới (dismiss stale approvals)
- [x] Bắt buộc các check CI xanh ([ci-cd.md](ci-cd.md#2-check-bắt-buộc-trước-khi-merge))
- [x] Bắt buộc branch cập nhật với `main` trước khi merge
- [x] Bắt buộc giải quyết hết conversation
- [x] Chỉ cho phép **squash merge**; tự xoá branch sau khi merge
- [x] Không cho force push, không cho xoá `main`
- [ ] Admin cũng phải tuân theo (khuyến nghị bật)
