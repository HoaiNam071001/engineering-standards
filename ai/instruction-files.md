# File hướng dẫn cho AI: CLAUDE.md, AGENTS.md, rules

Mẫu: [templates/CLAUDE.template.md](../templates/CLAUDE.template.md).

## 1. Đặt ở đâu

| File | Phạm vi | Commit? |
|---|---|---|
| `./CLAUDE.md` (hoặc `./.claude/CLAUDE.md`) | Cả dự án, chia sẻ với team | ✅ |
| `./AGENTS.md` | Dùng chung cho nhiều công cụ AI (xem mục 5) | ✅ |
| `<thư-mục-con>/CLAUDE.md` | Riêng một package/app trong monorepo; chỉ nạp khi AI làm việc trong thư mục đó | ✅ |
| `.claude/rules/*.md` có `paths` | Quy tắc cho một loại file / thư mục | ✅ |
| `./CLAUDE.local.md` | Ghi chú cá nhân cho dự án | ❌ thêm vào `.gitignore` |
| `~/.claude/CLAUDE.md` | Sở thích cá nhân cho mọi dự án | (máy cá nhân) |

Monorepo:
```
CLAUDE.md                    # chung: lệnh root, quy ước chung, cấu trúc monorepo
apps/web/CLAUDE.md           # riêng FE: Next.js, component, styling
apps/api/CLAUDE.md           # riêng BE: NestJS, migration, module
.claude/rules/migrations.md  # chỉ nạp khi đụng tới file migration
```

## 2. Viết gì

**Có**:
- Lệnh: chạy dev, test hẹp, lint, typecheck, `verify`, migration.
- Cấu trúc thư mục ở mức cao + luồng "ẩn" (auto-discovery, codegen, prerender).
- **Quy tắc quan trọng nhất** và dấu hiệu nhận biết đang làm sai.
- Quy ước không suy ra được từ code; trỏ tới bộ chuẩn thay vì chép lại.
- Bảng "dùng component/helper nào cho việc gì".
- **Non-goals**: những gì dự án cố ý không có.
- Lỗi AI từng mắc lặp lại (mỗi lỗi một dòng, kèm cách đúng).

**Không**:
- Thứ linter/formatter đã ép (thụt lề, dấu chấm phẩy).
- Thứ AI tự thấy khi đọc `package.json` hay cấu trúc folder.
- Tài liệu dài (API spec, style guide đầy đủ) → để skill hoặc rule.
- Secret, URL nội bộ nhạy cảm.

## 3. Viết thế nào

| Nguyên tắc | ❌ | ✅ |
|---|---|---|
| **Cụ thể, kiểm chứng được** | "Viết code sạch" | "Component ≤ 250 dòng; quá thì tách theo `stacks/react/components.md`" |
| | "Test cẩn thận" | "Chạy `pnpm vitest run <path>` cho file đã sửa trước khi báo xong" |
| **Kèm lý do** cho quy tắc không hiển nhiên | "Không dùng `new Date()` trong render" | "... vì trang được prerender, render khác nhau giữa server và client gây lỗi hydration" |
| **Có dấu hiệu nhận biết sai** | "Đừng đăng ký route tay" | "Nếu thấy phải sửa `App.tsx` để module mới hiện ra → đang làm sai" |
| **Ngắn**: dưới ~200 dòng | Dán cả style guide | Trỏ tới file; dùng rule có `paths` |
| **Nhất quán** | Hai chỗ nói ngược nhau | Rà định kỳ, xoá quy tắc cũ |
| **Gạch đầu dòng, có heading** | Đoạn văn dày đặc | Nhóm theo mục |

> File hướng dẫn là **ngữ cảnh**, không phải cấu hình bắt buộc. AI có thể bỏ sót. Thứ gì **phải** đúng mọi lần thì dùng hook ([hooks-and-permissions.md](hooks-and-permissions.md)).

## 4. Rule theo đường dẫn (`.claude/rules/`)

Giữ `CLAUDE.md` gọn bằng cách tách quy tắc chỉ áp dụng cho một phần code:

```markdown
---
paths:
  - "src/modules/**/*.controller.ts"
  - "src/modules/**/dto/*.ts"
---

# API rules
- Validate mọi input bằng schema `.strict()` (xem engineering-standards/architecture/api-design.md)
- Trả response DTO, không trả entity ORM
- Lỗi dùng AppError có `code`, đúng định dạng lỗi chuẩn
```

Rule gợi ý cho dự án JS/TS (mẫu tại `templates/claude-setup/dot-claude/rules/`):

| Rule | `paths` |
|---|---|
| `api.md` | controller, DTO, route handler |
| `migrations.md` | `prisma/migrations/**`, `**/migrations/**` |
| `tests.md` | `**/*.test.ts`, `**/*.spec.ts`, `e2e/**` |
| `components.md` | `src/components/**`, `src/features/**/components/**` |

## 5. Dùng chung cho nhiều công cụ AI

Team dùng nhiều công cụ (Claude Code, Cursor, Copilot, Codex...) → **một nguồn chính**, các file khác trỏ về:

```
AGENTS.md                        ← NGUỒN CHÍNH: quy ước chung, lệnh, cấu trúc
CLAUDE.md                        ← dòng đầu "@AGENTS.md", sau đó phần riêng của Claude Code
.cursor/rules/standards.mdc      ← trỏ tới AGENTS.md (hoặc Cursor tự đọc AGENTS.md)
.github/copilot-instructions.md  ← tóm tắt ngắn + link AGENTS.md
```

`CLAUDE.md`:
```markdown
@AGENTS.md

## Riêng cho Claude Code
- Skill: `/new-feature` → `/review` → `/ship`
- Subagent `code-reviewer` dùng trước khi mở PR
```

- Claude Code đọc `AGENTS.md` trực tiếp khi dự án **không có** `CLAUDE.md`; khi có cả hai, dùng import `@AGENTS.md` như trên để chắc chắn được nạp.
- Import (`@path`) giúp tổ chức file nhưng **không giảm token**: file được import nạp cùng lúc.
- Tên file và cách các công cụ đọc thay đổi theo phiên bản. Kiểm tra tài liệu của từng công cụ khi thiết lập.

## 6. Bảo trì

- **AI sai cùng một quy ước 2 lần** → thêm/sửa một dòng trong CLAUDE.md hoặc rule (trong PR, như code).
- Một comment review lặp lại nhiều lần → thành quy tắc trong CLAUDE.md, hoặc tốt hơn là thành rule lint/hook.
- Mỗi tháng (hoặc khi nâng model) rà lại: xoá quy tắc lỗi thời, mâu thuẫn, trỏ tới file/lệnh không còn tồn tại. Claude Code có `/doctor` hỗ trợ kiểm tra (xem tài liệu phiên bản đang dùng).
- File hướng dẫn được **review như code**: owner trong CODEOWNERS ([process/code-ownership.md](../process/code-ownership.md)).
