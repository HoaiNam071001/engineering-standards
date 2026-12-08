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
- **Chỉ cài phiên bản đã phát hành ít nhất 7 ngày.** Các vụ chiếm quyền tài khoản npm để phát hành bản chứa mã độc thường bị phát hiện và gỡ trong vài giờ đến vài ngày; chờ 7 ngày tránh được phần lớn. Cấu hình ở cả hai nơi:
  ```json
  // renovate.json
  { "extends": ["config:recommended"], "minimumReleaseAge": "7 days" }
  ```
  ```yaml
  # pnpm-workspace.yaml (pnpm ≥ 10.16), đơn vị: phút
  minimumReleaseAge: 10080
  minimumReleaseAgeExclude:
    - '@my-org/*'          # package nội bộ không cần chờ
  ```
  Bản vá bảo mật khẩn cấp: được cài sớm hơn, ghi lý do trong PR. Package manager khác (npm, yarn, bun) có tuỳ chọn tương tự ở các phiên bản mới; kiểm tra tài liệu.
- Bật thêm tính năng chặn script cài đặt không cần thiết: pnpm 10 mặc định **không chạy** `postinstall` của dependency; chỉ cho phép package cần (`onlyBuiltDependencies`).

## 4. Cập nhật

| Loại | Tần suất | Cách |
|---|---|---|
| Lỗ hổng high/critical | Trong 1 sprint (critical: ngay) | Renovate/Dependabot + `pnpm audit` trong CI |
| Patch / minor | Hằng tuần, gom PR | Renovate tự tạo PR, tự merge nếu CI xanh (với devDependencies) |
| Major | Có kế hoạch, mỗi PR một package | Đọc changelog/migration guide, chạy đủ test |
| Node.js | Theo bản LTS | Cập nhật `.nvmrc`, `engines`, Docker image cùng lúc |

## 5. Sửa lỗi trong thư viện bên thứ ba

Thư viện có bug mà chưa có bản sửa:

1. Tìm issue/PR có sẵn ở repo thư viện; có bản mới sửa rồi thì nâng cấp.
2. Chưa có → **patch có commit**, không fork, không sửa tay trong `node_modules`:
   ```bash
   pnpm patch some-lib@1.2.3          # mở thư mục tạm để sửa
   pnpm patch-commit <thư-mục-tạm>    # tạo patches/some-lib@1.2.3.patch và khai báo trong cấu hình pnpm
   ```
   (npm/yarn classic: `patch-package`.)
3. Ghi link issue gốc trong mô tả PR và trong comment ở đầu file `.patch`; gửi bản sửa lên thư viện gốc nếu được.
4. Khi nâng cấp thư viện: patch không áp được sẽ báo lỗi lúc cài, kiểm tra xem bản mới đã sửa chưa rồi xoá patch.

Chỉ fork khi phải sửa lớn và lâu dài, và coi như nhận luôn việc bảo trì bản fork.

## 6. Gỡ bỏ

- Định kỳ (mỗi quý) chạy `knip` hoặc `depcheck` để tìm dependency, export, file không dùng.
- Gỡ package không còn dùng trong cùng PR xoá code dùng nó.
