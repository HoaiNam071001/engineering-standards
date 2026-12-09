# Bộ cấu hình AI mẫu (Claude Code)

Cài vào dự án:

```bash
path/to/engineering-standards/scripts/setup-ai.sh /path/to/project --stack react,nextjs --tooling [--pm pnpm|npm|yarn]
```

- `--stack`: nhúng `core/RULES.md` + `stacks/<stack>/RULES.md` (đã tự thêm stack phụ thuộc) vào `AGENTS.md`, nên AI luôn có luật cứng trong ngữ cảnh mà không phải đọc file. Chỉ ghi vào `AGENTS.md` mới tạo. Đường dẫn repo chuẩn được điền sẵn; nếu `AGENTS.md` dùng chung nhiều máy thì sửa lại đường dẫn đó.
- `--tooling`: copy ESLint, Prettier, tsconfig, commitlint, husky từ [templates/tooling/](../tooling/README.md). Lint ép quy tắc bằng máy, không tốn token ngữ cảnh.

Folder tên `dot-claude/` (không phải `.claude/`) để Claude Code **không** nạp các hook/agent/rule mẫu khi bạn đang làm việc trong chính repo bộ chuẩn này. Script copy nó thành `.claude/` trong dự án đích.

## Nội dung

```
dot-claude/                          → copy thành .claude/
├── settings.json                    quyền allow/ask/deny + đăng ký hook
├── hooks/
│   ├── protect-files.sh             PreToolUse: chặn sửa .env, lockfile, .git, generated, migration đã commit
│   ├── block-dangerous-commands.sh  PreToolUse: chặn rm -rf root, force push, push thẳng main, reset DB,
│   │                                  DROP TABLE, đọc .env, curl | sh, publish/deploy prod
│   ├── format-changed-file.sh       PostToolUse: Prettier file vừa sửa
│   ├── lint-changed-file.sh         PostToolUse: ESLint (hoặc Oxlint) file vừa sửa; lỗi → gửi lại AI
│   ├── verify-on-stop.sh            Stop: có thay đổi JS/TS → chạy verify:quick / typecheck; lỗi → AI sửa tiếp
│   └── reinject-context.sh          SessionStart(compact): nhắc lại lệnh verify, branch, commit gần đây
├── agents/
│   ├── code-reviewer.md             review diff theo checklist bộ chuẩn, chỉ đọc
│   └── test-writer.md               viết + chạy test cho code vừa đổi
└── rules/                           nạp theo đường dẫn file
    ├── api.md                       controller, DTO, route handler, server action
    ├── migrations.md                schema / migration
    ├── tests.md                     file test
    └── components.md                component React
```

Script cũng tạo `AGENTS.md` (nguồn chính, từ [CLAUDE.template.md](../CLAUDE.template.md)) + `CLAUDE.md` import nó, và thêm `CLAUDE.local.md`, `.claude/settings.local.json` vào `.gitignore`. File đã tồn tại **không bị ghi đè**.

## Yêu cầu

- **bash**: macOS/Linux có sẵn; Windows dùng Git Bash hoặc WSL (hook và `setup-ai.sh` không chạy trong PowerShell/cmd thuần).
- `jq` trên máy (hook đọc JSON đầu vào). Thiếu `jq` → hook không chặn gì (fail-open).
- Package manager: hook tự nhận theo lockfile (pnpm / yarn / npm). `settings.json` mặc định viết cho pnpm; cài với `--pm npm|yarn` để đổi.
- Script `verify:quick` hoặc `typecheck` trong `package.json` để hook Stop có việc để chạy.
- ESLint hoặc Oxlint, Prettier cài trong dự án (thiếu thì hook tương ứng tự bỏ qua).

## Tuỳ chỉnh sau khi cài

1. `settings.json`: nếu không dùng `--pm`, đổi `pnpm` thành package manager của dự án; thêm lệnh an toàn hay dùng vào `allow`.
2. `hooks/protect-files.sh`: thêm đường dẫn cần bảo vệ của dự án.
3. `rules/*.md`: sửa `paths` cho khớp cấu trúc thư mục.
4. `agents/*.md`: chỉnh `model` theo chi phí; thêm checklist riêng của dự án.

Đã chạy thử: các hook được kiểm tra với đầu vào mẫu (chặn đúng / cho qua đúng), hook lint với ESLint thật, script cài đặt trên thư mục trống và chạy lại lần hai (không ghi đè).

Chi tiết và lý do: [ai/hooks-and-permissions.md](../../ai/hooks-and-permissions.md), [ai/skills-and-subagents.md](../../ai/skills-and-subagents.md), [ai/instruction-files.md](../../ai/instruction-files.md).

> Cú pháp hook/permission/agent theo tài liệu Claude Code tại thời điểm viết. Kiểm tra lại tài liệu chính thức khi nâng phiên bản.
