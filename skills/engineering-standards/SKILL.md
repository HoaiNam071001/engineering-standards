---
name: engineering-standards
description: Apply the team's JS/TS coding standards and architecture (React, Next.js, Node.js/NestJS) when writing, reviewing, refactoring or scaffolding code, or when asked about conventions, project structure or API design.
---

# Engineering Standards

Bộ chuẩn nằm trong repo `engineering-standards`. Skill này hướng dẫn Claude **đọc đúng file chuẩn** và **áp dụng** khi làm việc với code.

## Khi nào dùng

- Viết code mới, tạo dự án / module / feature mới
- Review code hoặc Pull Request
- Refactor
- Trả lời câu hỏi về quy ước, cấu trúc thư mục, kiến trúc, thiết kế API

## Bước 1: Xác định stack của dự án

Xem `package.json`, file cấu hình (`next.config.*`, `vite.config.*`, `nest-cli.json`) để biết dự án thuộc loại nào, rồi đọc các file chuẩn tương ứng **theo thứ tự**:

| Dự án | Đọc |
|---|---|
| Mọi dự án | `core/principles.md`, `core/naming.md`, `core/error-handling.md` |
| JS/TS | `stacks/javascript/coding-style.md`, `stacks/typescript/coding-style.md` |
| React (Vite) | + `stacks/react/*`, `architecture/frontend.md` |
| Next.js | + `stacks/react/coding-style.md`, `stacks/nextjs/*`, `architecture/frontend.md` |
| Node.js / NestJS / Express | + `stacks/nodejs/*`, `architecture/backend.md`, `architecture/api-design.md` |
| Monorepo FE + BE | + `architecture/monorepo.md` |

Chỉ đọc file cần cho việc đang làm, không nạp toàn bộ repo.
Nếu stack chưa có trong `stacks/`, áp dụng `core/` + `architecture/` và báo người dùng rằng có thể thêm stack bằng `./scripts/new-stack.sh <tên>`.

**Thứ tự ưu tiên khi mâu thuẫn**: quy ước sẵn có trong dự án (nếu là quyết định có chủ đích, ví dụ có ADR) > `stacks/<stack>/` > `core/`.

## Bước 2: Áp dụng

### Khi viết code mới
- Đặt file đúng vị trí theo `project-structure.md` của stack.
- Theo quy tắc đặt tên (`core/naming.md`) và coding style của stack.
- Validate input ở biên bằng Zod; xử lý lỗi theo `core/error-handling.md`.
- Viết test kèm theo cho logic nghiệp vụ (`core/testing.md`).
- API mới theo `architecture/api-design.md` (URL, status code, định dạng lỗi, phân trang).

### Khi scaffold dự án mới
- Dựng cấu trúc thư mục theo `project-structure.md` của stack.
- Copy cấu hình từ `tooling.md`: ESLint, Prettier, tsconfig, Husky, lint-staged, commitlint, CI, `.editorconfig`.
- Tạo `.env.example`, `README.md`, `docs/adr/0001-*.md`, `.github/pull_request_template.md` (mẫu trong `core/git.md`).

### Khi review code
Dùng checklist trong `core/code-review.md` + "Checklist nhanh" ở `README.md` của mỗi stack liên quan. Với mỗi vấn đề:
- Ghi **file:dòng**, quy tắc bị vi phạm (dẫn link file chuẩn), và cách sửa cụ thể.
- Gắn mức độ: *(bắt buộc)*, `nit:`, `suggestion:`, `question:`.
- Ưu tiên vấn đề về đúng đắn, bảo mật, kiến trúc trước; style để sau (thứ linter bắt được thì gợi ý thêm rule thay vì liệt kê từng chỗ).

### Khi refactor
- Giữ nguyên hành vi; đảm bảo có test bao phủ trước khi sửa.
- Refactor lớn tách PR riêng khỏi thay đổi tính năng.

## Bước 3: Commit

Commit message theo Conventional Commits (`core/git.md`): `feat(scope): ...`, `fix(scope): ...`.

## Không được

- Không dùng `any`, `enum`, `var`, default export (trừ file framework yêu cầu).
- Không để `console.log`, `catch {}` rỗng, secret trong code.
- Không import chéo giữa các feature/module (chỉ qua public API `index.ts` / module export).
- Không thêm abstraction, thư viện, hoặc layer khi chưa có nhu cầu thật (KISS, YAGNI).
