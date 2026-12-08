# Chính sách dependency

Mỗi package thêm vào là code bạn phải bảo trì, cập nhật và chịu rủi ro bảo mật. Thêm có cân nhắc.

## 1. Trước khi thêm package

Trả lời được các câu sau (ghi ngắn trong mô tả PR):

| Câu hỏi | Ngưỡng gợi ý |
|---|---|
| Có tự viết được trong < ~30 dòng, dễ test không? | Có → **tự viết**, đừng thêm package (`left-pad` problem) |
| Đã có package khác trong dự án làm việc này chưa? | Có → dùng cái đang có |
| Còn được duy trì? | Release / commit trong 6–12 tháng gần đây, issue được phản hồi |
| Mức độ phổ biến | Lượt tải hàng tuần, số dự án dùng; ưu tiên thư viện được hệ sinh thái chấp nhận rộng |
| Kích thước (FE) | Kiểm tra trên bundlephobia/pkg-size; có hỗ trợ tree-shaking (ESM)? |
| Số dependency kéo theo | Càng ít càng tốt |
| TypeScript | Có type sẵn hoặc `@types/*` chất lượng |
| License | MIT, Apache-2.0, BSD, ISC: được. GPL/AGPL/không có license: **hỏi trước** |
| Lỗ hổng bảo mật | `pnpm audit` sạch ở mức high/critical |

Thay đổi lớn (đổi framework, ORM, state manager, UI library) → viết **ADR**.

## 2. Thư viện chuẩn đã chọn

Không thêm thư viện thứ hai cho cùng một việc nếu chưa có ADR:

| Việc | Thư viện |
|---|---|
| Validate | `zod` |
| Ngày giờ | `date-fns` (hoặc `dayjs`, chọn một) |
| Server state (FE) | `@tanstack/react-query` |
| Form | `react-hook-form` |
| Client state | `zustand` |
| HTTP client | `fetch` (wrapper `api-client`) hoặc `ky`/`axios`, chọn một |
| Class CSS | `clsx` + `tailwind-merge` |
| Logging (BE) | `pino` |
| Test | `vitest`, `@testing-library/*`, `msw`, `playwright` |

## 3. Quản lý phiên bản

- **Commit lockfile**; CI dùng `pnpm install --frozen-lockfile`.
- Một package manager cho cả dự án (`"packageManager"` trong `package.json` + corepack).
- `dependencies` chỉ chứa thứ cần lúc chạy; tool build/test để `devDependencies`.
- Không cài package global để chạy script dự án; dùng `pnpm exec` / `pnpm dlx`.

## 4. Cập nhật

| Loại | Tần suất | Cách |
|---|---|---|
| Lỗ hổng high/critical | Trong 1 sprint (critical: ngay) | Renovate/Dependabot + `pnpm audit` trong CI |
| Patch / minor | Hằng tuần, gom PR | Renovate tự tạo PR, tự merge nếu CI xanh (với devDependencies) |
| Major | Có kế hoạch, mỗi PR một package | Đọc changelog/migration guide, chạy đủ test |
| Node.js | Theo bản LTS | Cập nhật `.nvmrc`, `engines`, Docker image cùng lúc |

## 5. Gỡ bỏ

- Định kỳ (mỗi quý) chạy `knip` hoặc `depcheck` để tìm dependency, export, file không dùng.
- Gỡ package không còn dùng trong cùng PR xoá code dùng nó.
