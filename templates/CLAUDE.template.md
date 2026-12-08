# CLAUDE.md

<!--
Mẫu cho từng dự án: copy file này vào root dự án và đổi tên thành CLAUDE.md (hoặc AGENTS.md cho agent khác).
File mẫu cố ý KHÔNG tên CLAUDE.md để Claude Code không nạp nó như hướng dẫn thật trong repo này.
Giữ NGẮN (dưới 200 dòng, càng ngắn càng tốt): file này được nạp vào mọi phiên, mỗi dòng đều tốn token.
Chỉ ghi điều AI không tự suy ra được nhanh từ code. Mỗi quy tắc nên kèm "vì sao".
Xoá các mục không dùng.
-->

## Dự án

<1–2 câu: sản phẩm làm gì, cho ai.>
Stack: <ví dụ Next.js 15 App Router + TypeScript + TanStack Query + Prisma/PostgreSQL>
Chuẩn code: theo `engineering-standards` (core + stacks: javascript, typescript, react, nextjs).

## Quy tắc quan trọng nhất

<!-- 1–3 quy tắc mà nếu vi phạm thì phá vỡ thiết kế của dự án. Viết rõ dấu hiệu nhận biết đang làm sai. -->
<Ví dụ: "Thêm một báo cáo mới = thêm một folder trong `src/modules/`. Không sửa gì khác.
Nếu thấy mình phải sửa `App.tsx` hay `registry/` chỉ để báo cáo mới hiện ra, dừng lại: đang làm sai cách.">

## Lệnh

```bash
pnpm dev                      # chạy local (cần docker compose up -d)
pnpm vitest run <path>        # test hẹp, ưu tiên dùng lệnh này
pnpm lint && pnpm typecheck   # kiểm tra trước khi báo xong
pnpm db:migrate               # tạo migration sau khi sửa schema
```

### Dùng lệnh này, không dùng lệnh kia

<!-- Ghi những lệnh "trông đúng" nhưng thiếu cấu hình của dự án. -->
| ✅ Dùng | ❌ Không dùng | Vì sao |
|---|---|---|
| `pnpm test` | `npx vitest` | Script có sẵn setup DB test và biến môi trường |
| `pnpm lint` | `eslint src/` | Script có `--max-warnings 0` và lint cả file config |
| `pnpm db:migrate` | `prisma db push` | `db push` không tạo file migration |

### Bẫy

<!-- Lệnh báo lỗi giả, lệnh cần cài thêm, việc cần làm trước. Mỗi dòng: triệu chứng → cách xử lý. -->
- <Ví dụ: `pnpm typecheck` báo thiếu type Prisma → chạy `pnpm db:generate` trước.>
- <Ví dụ: test tích hợp cần Docker đang chạy; báo `ECONNREFUSED 5432` nghĩa là chưa `docker compose up -d`.>

### Thế nào là xong

Chưa được báo "xong" nếu `pnpm lint`, `pnpm typecheck`, `pnpm test` (phần liên quan) và `pnpm build` chưa xanh. Không đủ điều kiện chạy (thiếu Docker, thiếu secret) thì nói rõ lệnh nào chưa chạy.

## Cấu trúc & luồng chính

```
src/app/          # routing, file mỏng
src/features/x/   # nghiệp vụ theo feature, import qua index.ts
src/components/   # UI dùng chung, không nghiệp vụ
src/constants/    # hằng số toàn app
```

<!-- Nếu có cơ chế "ẩn" (auto-discovery, codegen, prerender), vẽ sơ đồ 3–5 dòng: -->
<Ví dụ:
```
registry/modules.ts
  ├─ glob meta.ts   → nạp ngay → trang danh sách
  └─ glob index.tsx → lazy     → chỉ tải khi mở module
```>

## Component dùng chung: dùng cái nào cho việc gì

<!-- Bảng ngắn; xem engineering-standards/stacks/react/components.md -->
| Component | Dùng khi | Không dùng khi |
|---|---|---|
| `DataTable` | Danh sách cần sort/phân trang | Bảng tĩnh vài dòng → `Table` |

Tìm trong bảng trước khi tự viết markup. UI lặp ở nơi thứ 2 → thêm component + thêm dòng vào bảng.

## Quy tắc bắt buộc

- File ≤ 300 dòng, component ≤ 250 dòng; UI lặp ở nơi thứ 2 → tách component
- Không hardcode: route → `ROUTES`, text → i18n, số → constants
- Không `any`, không `enum`, named export
- Validate input bằng Zod; lỗi dùng `AppError` có `code`
- Render tất định nếu có SSR/SSG: không `Date.now()`, `Math.random()`, `window` trong render
- Commit theo Conventional Commits
- Lint báo lỗi → **sửa code**, không tắt rule, không thêm `eslint-disable`/`@ts-ignore` (ngoại lệ phải hỏi trước và ghi lý do)

## Làm việc tiết kiệm token

- Tìm bằng grep/tên symbol trước, chỉ đọc đoạn dòng cần thiết
- Không đọc: `node_modules/`, `.next/`, `dist/`, `coverage/`, lockfile, file generated
- Lọc output lệnh (`| head`, `| grep`) trước khi đọc
- Nêu giả thuyết trước khi sửa; diff nhỏ, đúng phạm vi; refactor để PR riêng
- Không tự bịa nội dung nghiệp vụ / dữ liệu: thiếu thông tin thì hỏi

## Skill của dự án

<!-- Nếu có .claude/skills/, liệt kê theo vòng đời công việc. Ví dụ: -->
`/new-module` (dựng khung) → `/update-module` (thêm/sắp xếp nội dung) → `/complete-module` (kiểm tra và chốt)

## Không làm (non-goals)

<!-- Những thứ dự án cố ý KHÔNG có, để AI không "tiện tay" thêm vào. -->
<Ví dụ: "Không có database, không auth: đây là site tĩnh, nội dung nằm trong repo.
Không tạo file danh sách module viết tay; nếu có vẻ cần, hãy sửa pattern glob trong registry.">

## Lưu ý riêng của dự án

<Những thứ dễ sai: ví dụ "tiền lưu số nguyên VND", "múi giờ hiển thị Asia/Ho_Chi_Minh", "không sửa file trong src/generated/".>
