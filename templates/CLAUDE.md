# CLAUDE.md

<!--
Mẫu cho từng dự án: copy file này vào root dự án (đặt tên CLAUDE.md, hoặc AGENTS.md cho agent khác).
Giữ NGẮN (≤ ~80 dòng): file này được nạp vào mọi phiên, mỗi dòng đều tốn token.
Chỉ ghi điều AI không tự suy ra được nhanh từ code.
-->

## Dự án

<1–2 câu: sản phẩm làm gì, cho ai.>
Stack: <ví dụ Next.js 15 App Router + TypeScript + TanStack Query + Prisma/PostgreSQL>
Chuẩn code: theo `engineering-standards` (core + stacks: javascript, typescript, react, nextjs).

## Lệnh

```bash
pnpm dev                      # chạy local (cần docker compose up -d)
pnpm vitest run <path>        # test hẹp, ưu tiên dùng lệnh này
pnpm lint && pnpm typecheck   # kiểm tra trước khi báo xong
pnpm db:migrate               # tạo migration sau khi sửa schema
```

## Cấu trúc (chỉ phần quan trọng)

```
src/app/          # routing, file mỏng
src/features/x/   # nghiệp vụ theo feature, import qua index.ts
src/components/   # UI dùng chung, không nghiệp vụ
src/constants/    # hằng số toàn app
```

## Quy tắc bắt buộc

- File ≤ 300 dòng, component ≤ 250 dòng; UI lặp ở nơi thứ 2 → tách component
- Không hardcode: route → `ROUTES`, text → i18n, số → constants
- Không `any`, không `enum`, named export
- Validate input bằng Zod; lỗi dùng `AppError` có `code`
- Commit theo Conventional Commits

## Làm việc tiết kiệm token

- Tìm bằng grep/tên symbol trước, chỉ đọc đoạn dòng cần thiết
- Không đọc: `node_modules/`, `.next/`, `dist/`, `coverage/`, lockfile, file generated
- Lọc output lệnh (`| head`, `| grep`) trước khi đọc
- Nêu giả thuyết trước khi sửa; diff nhỏ, đúng phạm vi; refactor để PR riêng

## Lưu ý riêng của dự án

<Những thứ dễ sai: ví dụ "tiền lưu số nguyên VND", "múi giờ hiển thị Asia/Ho_Chi_Minh", "không sửa file trong src/generated/".>
