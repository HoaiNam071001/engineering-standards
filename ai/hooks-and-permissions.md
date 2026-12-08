# Hook & Quyền: rào chắn cho AI

> Dòng "không sửa `.env`" trong CLAUDE.md là **lời nhờ**. Hook `PreToolUse` chặn việc sửa đó và quy tắc `permissions.deny` mới là **luật**.
> Thứ gì phải đúng mọi lần → hook / quyền, không phải hướng dẫn.

Cấu hình mẫu đầy đủ: `templates/claude-setup/dot-claude/settings.json` + `hooks/`. Cài bằng `scripts/setup-ai.sh`.

## 1. Quyền (`.claude/settings.json` → `permissions`)

```json
{
  "permissions": {
    "allow": [
      "Bash(pnpm lint*)", "Bash(pnpm typecheck*)", "Bash(pnpm test*)", "Bash(pnpm vitest *)",
      "Bash(pnpm verify*)", "Bash(git status*)", "Bash(git diff*)", "Bash(git log*)"
    ],
    "ask": [
      "Bash(pnpm add *)", "Bash(pnpm remove *)", "Bash(git push*)",
      "Bash(pnpm db:migrate*)", "Edit(/prisma/migrations/**)"
    ],
    "deny": [
      "Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)", "Read(**/*.pem)",
      "Edit(./.env)", "Edit(./.env.*)", "Edit(/pnpm-lock.yaml)",
      "Bash(git push --force*)", "Bash(git push -f*)", "Bash(rm -rf *)",
      "Bash(prisma migrate reset*)", "Bash(pnpm prisma migrate reset*)"
    ]
  }
}
```

| Nhóm | Nguyên tắc |
|---|---|
| `allow` | Lệnh **chỉ đọc hoặc kiểm tra** an toàn, chạy thường xuyên → không hỏi, AI làm nhanh hơn |
| `ask` | Lệnh **thay đổi trạng thái chung**: thêm dependency, push, migration |
| `deny` | Secret, lệnh phá huỷ. Dự án cần bảo mật cao có thể chặn thêm `Bash(curl *)`, `Bash(wget *)` và chỉ cho `WebFetch(domain:...)` cụ thể |

- Thứ tự đánh giá: **deny → ask → allow**. Allow cụ thể **không** mở được ngoại lệ cho deny rộng hơn.
- Chặn đọc file nhạy cảm bằng `Read(...)` deny. File `.claudeignore` **không có tác dụng**.
- Quy tắc Bash so khớp theo chuỗi lệnh, có thể bị lách (lệnh lồng, `sh -c`, đường dẫn tuyệt đối). Với yêu cầu bảo mật cao, kết hợp **sandbox** của Claude Code và không để secret production trên máy dev.
- `settings.json` (commit, dùng chung) vs `settings.local.json` (cá nhân, không commit).

## 2. Hook chuẩn cho dự án JS/TS

| Hook | Sự kiện | Làm gì | Script mẫu |
|---|---|---|---|
| **Bảo vệ file** | `PreToolUse` · `Edit\|Write` | Chặn sửa `.env*`, lockfile, `.git/`, migration đã commit, file generated | `protect-files.sh` |
| **Chặn lệnh nguy hiểm** | `PreToolUse` · `Bash` | Chặn `rm -rf` ở root, force push vào `main`, reset DB, `DROP TABLE`, đọc `.env` qua `cat` | `block-dangerous-commands.sh` |
| **Format sau khi sửa** | `PostToolUse` · `Edit\|Write` | Chạy Prettier trên file vừa sửa | lệnh trực tiếp |
| **Lint sau khi sửa** | `PostToolUse` · `Edit\|Write` | Chạy ESLint trên file vừa sửa; lỗi → gửi lại cho AI tự sửa | `lint-changed-file.sh` |
| **Kiểm chứng trước khi dừng** | `Stop` | Có file thay đổi → chạy typecheck; lỗi → AI chưa được dừng | `verify-on-stop.sh` |
| **Nhắc lại ngữ cảnh** | `SessionStart` · `compact` | Sau khi nén hội thoại, nhắc lại lệnh verify + quy tắc chính + commit gần đây | lệnh trực tiếp |

```json
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Edit|Write", "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect-files.sh" }] },
      { "matcher": "Bash", "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-dangerous-commands.sh" }] }
    ],
    "PostToolUse": [
      { "matcher": "Edit|Write", "hooks": [
        { "type": "command", "command": "f=$(jq -r '.tool_input.file_path // empty') && [ -n \"$f\" ] && npx prettier --write --ignore-unknown \"$f\" >/dev/null 2>&1 || true" },
        { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/lint-changed-file.sh" }
      ] }
    ],
    "Stop": [
      { "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/verify-on-stop.sh", "timeout": 180 }] }
    ]
  }
}
```

### Cơ chế cần biết

- Hook nhận JSON qua **stdin** (`tool_input.file_path`, `tool_input.command`, `stop_hook_active`...). Dùng `jq` để đọc.
- **Exit 0**: không phản đối (với `PreToolUse`, việc vẫn đi qua luồng xin quyền bình thường, exit 0 không có nghĩa là cho phép).
- **Exit 2**: chặn; nội dung ghi ra **stderr** được gửi lại cho AI làm phản hồi để nó đổi cách làm (với các sự kiện hỗ trợ).
- `$CLAUDE_PROJECT_DIR` trỏ tới root dự án. Script phải có quyền chạy (`chmod +x`).
- **Hook `Stop` phải kiểm tra `stop_hook_active`** để không lặp vô hạn (Claude Code cũng tự ngắt sau nhiều lần chặn liên tiếp).

### Quy tắc viết hook

- **Nhanh**: hook chạy rất thường xuyên. Lint/format **chỉ file vừa sửa**; Stop hook chỉ chạy typecheck (test đầy đủ để CI).
- **Thông báo lỗi hướng dẫn cách sửa**, không chỉ "bị chặn": `Blocked: .env is protected. Ask the user to change secrets manually.`
- **Không phụ thuộc mạng**, không cần secret.
- **Fail-open có kiểm soát**: thiếu công cụ (chưa cài ESLint) → bỏ qua lặng lẽ, không chặn mọi thứ.
- Commit hook vào repo (`.claude/hooks/`), review như code.

## 3. Hook khác có thể thêm

| Nhu cầu | Gợi ý |
|---|---|
| Thông báo khi AI chờ bạn | `Notification` hook gọi thông báo hệ điều hành |
| Ghi log lệnh AI chạy (audit) | `PreToolUse` · `Bash` ghi `command` vào file log |
| Kiểm tra AI đã làm đủ việc trước khi dừng | `Stop` hook dạng `prompt`/`agent` (đánh giá bằng model; tốn token hơn) |
| Chặn commit thẳng vào `main` | `PreToolUse` · `Bash` kiểm tra `git commit` khi đang ở `main` |

> Cú pháp hook và tên sự kiện thay đổi theo phiên bản Claude Code. Kiểm tra tài liệu chính thức (Hooks reference) khi nâng cấp.

## 4. Công cụ AI khác

Cursor, Copilot, Codex có cơ chế quyền/hook riêng (hoặc chưa có). Nguyên tắc giữ nguyên: **không để secret production trên máy dev**, **branch protection + CI** là lớp chặn cuối cùng cho mọi công cụ ([process/code-ownership.md](../process/code-ownership.md#3-branch-protection)).
