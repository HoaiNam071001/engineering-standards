---
name: engineering-standards
description: Apply the team's JS/TS coding standards and architecture (React, Next.js, Node.js/NestJS) when writing, reviewing, debugging, refactoring or scaffolding code, or when asked about conventions, project structure or API design.
---

# Engineering Standards

Bộ chuẩn nằm trong repo `engineering-standards`. Skill này hướng dẫn Claude **đọc đúng file chuẩn** và **áp dụng** khi làm việc với code.

## Khi nào dùng

- Viết code mới, tạo dự án / module / feature mới
- Review code hoặc Pull Request
- Refactor
- Trả lời câu hỏi về quy ước, cấu trúc thư mục, kiến trúc, thiết kế API

## Bước 1: Xác định stack của dự án

Xem `package.json`, `go.mod`, file cấu hình (`next.config.*`, `vite.config.*`, `nest-cli.json`) để biết dự án thuộc loại nào, rồi đọc các file chuẩn tương ứng **theo thứ tự**:

| Dự án | Đọc |
|---|---|
| Mọi dự án | `core/principles.md`, `core/naming.md`, `core/code-organization.md`, `core/error-handling.md` |
| JS/TS | `stacks/javascript/coding-style.md`, `stacks/typescript/coding-style.md` |
| React (Vite) | + `stacks/react/*`, `architecture/frontend.md` |
| Next.js | + `stacks/react/coding-style.md`, `stacks/react/components.md`, `stacks/nextjs/*`, `architecture/frontend.md` |
| Node.js / NestJS / Express | + `stacks/nodejs/*`, `architecture/backend.md`, `architecture/api-design.md` |
| Go | `stacks/go/*`, `architecture/backend.md`, `architecture/api-design.md` (không cần các file JS/TS) |
| Monorepo FE + BE | + `architecture/monorepo.md` |

Đọc thêm **theo việc đang làm**:

| Việc | File |
|---|---|
| Gọi API, mutation, tìm kiếm (FE) | `stacks/react/async-data.md` |
| Form | `stacks/react/forms.md`, `core/i18n.md` |
| Style, UI | `stacks/react/styling.md`, `stacks/react/components.md`, `core/accessibility.md` |
| Text hiển thị | `core/i18n.md` |
| Ngày giờ, tiền | `core/datetime-money.md` |
| Schema DB, migration, query | `architecture/database.md` |
| Cache | `architecture/caching.md` |
| Thêm thư viện, sửa bug thư viện | `core/dependencies.md` |
| Feature flag | `core/feature-flags.md` |
| Test | `core/testing.md` (BE: mục "5 đầu ra", queue; Node: `stacks/nodejs/tooling.md#test`; E2E: `stacks/react/tooling.md#e2e-playwright`) |
| Server Action, cache tag, ảnh (Next.js) | `stacks/nextjs/coding-style.md` |
| Lỗi lint, cấu hình ESLint | `stacks/javascript/tooling.md` (sửa code theo `message` của rule, không tắt rule) |
| Backup, quyền DB | `architecture/database.md` |
| Shutdown, health check, runbook | `stacks/nodejs/coding-style.md#10-graceful-shutdown`, `process/incidents.md#5-runbook` |
| Comment, tài liệu, deprecate | `core/documentation.md` |
| Tối ưu hiệu năng | `core/performance.md` |
| CI/CD, release, hotfix | `process/ci-cd.md`, `process/release.md` |
| Kiểm tra trước khi báo "xong" | `process/definition-of-done.md` |
| Thiết lập / cải thiện cấu hình AI (CLAUDE.md, hook, skill, subagent, MCP) | `ai/*`, `scripts/setup-ai.sh` |

Chỉ đọc file cần cho việc đang làm, không nạp toàn bộ repo.
Nếu stack chưa có trong `stacks/`, áp dụng `core/` + `architecture/`, tra repo chuyên biệt trong `references/external-repos.md`, và đề xuất thêm stack bằng skill `learn-from-repo` + `./scripts/new-stack.sh <tên>`.

**Thứ tự ưu tiên khi mâu thuẫn**: quy ước sẵn có trong dự án (nếu là quyết định có chủ đích, ví dụ có ADR) > `stacks/<stack>/` > `core/`.

## Bước 2: Áp dụng

### Khi viết code mới
- Đặt file đúng vị trí theo `project-structure.md` của stack.
- Giữ file ≤ 300 dòng, component ≤ 250 dòng, hàm ≤ 50 dòng; chạm ngưỡng thì tách theo `core/code-organization.md`.
- Trước khi tạo component/hàm mới, **tìm xem đã có bản dùng chung chưa** (`src/components/`, `src/hooks/`, `src/utils/`). UI lặp ở nơi thứ 2 → tách component; dùng ở ≥ 2 feature → chuyển xuống shared.
- Không hardcode: số, route, endpoint, key, trạng thái, mã lỗi, text, màu → dùng constants, `ROUTES`, i18n, design token.
- Theo quy tắc đặt tên (`core/naming.md`) và coding style của stack.
- Validate input ở biên bằng Zod; xử lý lỗi theo `core/error-handling.md`.
- Viết test kèm theo cho logic nghiệp vụ (`core/testing.md`).
- API mới theo `architecture/api-design.md` (URL, status code, định dạng lỗi, phân trang).

### Khi scaffold dự án mới
- Dựng cấu trúc thư mục theo `project-structure.md` của stack.
- Copy cấu hình từ `tooling.md`: ESLint, Prettier, tsconfig, Husky, lint-staged, commitlint, CI, `.editorconfig`.
- Tạo `.env.example`, `README.md`, `docs/adr/0001-*.md`, `.github/pull_request_template.md` (mẫu trong `core/git.md`).
- Chạy `scripts/setup-ai.sh <dự-án>` để tạo `.claude/` (hook, quyền, subagent, rule) + `AGENTS.md`/`CLAUDE.md`, rồi điền `AGENTS.md`.
- Thêm script `verify` / `verify:quick` vào `package.json`; chỉ định mẫu chuẩn cho từng loại code (`ai/codebase-readiness.md`).
- Tạo sẵn `src/constants/` và bộ component dùng chung cơ bản (`stacks/react/components.md` mục 5).

### Khi review code
Dùng checklist trong `core/code-review.md` + "Checklist nhanh" ở `README.md` của mỗi stack liên quan. Với mỗi vấn đề:
- Ghi **file:dòng**, quy tắc bị vi phạm (dẫn link file chuẩn), và cách sửa cụ thể.
- Gắn mức độ: *(bắt buộc)*, `nit:`, `suggestion:`, `question:`.
- Ưu tiên vấn đề về đúng đắn, bảo mật, kiến trúc trước; style để sau (thứ linter bắt được thì gợi ý thêm rule thay vì liệt kê từng chỗ).

### Khi debug
Theo `core/debugging.md`:
- Tái hiện → thu thập lỗi nguyên văn → khoanh vùng → **nêu giả thuyết trước khi sửa** → sửa nguyên nhân gốc → viết test tái hiện bug.
- Tiết kiệm token: tìm bằng grep/tên symbol rồi chỉ đọc đoạn dòng cần thiết; chạy test hẹp; lọc output lệnh (`| head`, `| grep`); không đọc `node_modules/`, `dist/`, `.next/`, lockfile, file generated.
- Mỗi lần sửa một chỗ; sau 2 lần sửa không được thì dừng lại, thu thập thêm thông tin thay vì đoán tiếp.
- Diff nhỏ, đúng phạm vi bug; refactor để PR riêng.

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
- Không tạo file vượt giới hạn dòng, không copy-paste component sang nơi thứ 2, không hardcode giá trị lặp lại.
- Không dùng float cho tiền, không lưu thời điểm không có múi giờ, không nối chuỗi để ghép câu hiển thị.
- Không thêm thư viện thứ hai cho việc đã có thư viện chuẩn (`core/dependencies.md`).
- Không báo "xong" khi chưa đạt `process/definition-of-done.md` (test, lint, typecheck xanh). Trước khi báo xong, rà lại: còn chỗ trống, `TODO`, placeholder, hoặc mô tả hứa nhiều hơn thứ đã làm không? Có thì nói rõ phần còn thiếu.
- Không tự bịa nội dung nghiệp vụ, số liệu, dữ liệu trông như thật; thiếu thông tin thì hỏi.
- Có SSR/SSG thì không dùng `Date.now()`, `Math.random()`, `window` trong render (`stacks/react/coding-style.md` mục 11).
