# Tiêu chuẩn làm việc với AI

Mục tiêu: AI (Claude Code, Cursor, Copilot, Codex...) viết code **đúng chuẩn dự án ngay từ lần đầu**, **tự kiểm chứng được**, **an toàn**, và **tốn ít token**.

## 3 lớp quyết định chất lượng code của AI

```
┌─────────────────────────────────────────────────────────────┐
│ 3. CÁCH GIAO VIỆC          yêu cầu rõ, lên kế hoạch, phiên sạch │  workflow.md
├─────────────────────────────────────────────────────────────┤
│ 2. LỚP MỞ RỘNG CỦA CÔNG CỤ  CLAUDE.md · rules · skill · subagent │  instruction-files.md
│                             hook · quyền · MCP · LSP             │  skills-and-subagents.md
│                                                                   │  hooks-and-permissions.md, mcp.md
├─────────────────────────────────────────────────────────────┤
│ 1. CODEBASE                 type · test · lint · cấu trúc · mẫu  │  codebase-readiness.md
└─────────────────────────────────────────────────────────────┘
```

Lớp 1 là nền móng: AI **bắt chước** code đang có và **dựa vào** test/type để biết mình sai. Lớp 2 dù tốt đến đâu cũng không bù được một codebase không có test, type lỏng, và mỗi nơi viết một kiểu.

| File | Nội dung |
|---|---|
| [codebase-readiness.md](codebase-readiness.md) | Checklist codebase "sẵn sàng cho AI" và cách chấm điểm |
| [instruction-files.md](instruction-files.md) | CLAUDE.md, AGENTS.md, `.claude/rules/`: viết gì, đặt đâu, dùng chung cho nhiều công cụ AI |
| [skills-and-subagents.md](skills-and-subagents.md) | Khi nào dùng skill, khi nào dùng subagent, cách viết |
| [hooks-and-permissions.md](hooks-and-permissions.md) | Ép buộc bằng hook, chặn lệnh nguy hiểm, quyền đọc/ghi |
| [mcp.md](mcp.md) | Kết nối AI với GitHub, DB, Sentry, Figma, trình duyệt một cách an toàn |
| [workflow.md](workflow.md) | Quy trình giao việc: khám phá → kế hoạch → làm → kiểm chứng → review |

Liên quan: [core/ai-assisted-coding.md](../core/ai-assisted-coding.md) (trách nhiệm với code AI viết), [core/debugging.md](../core/debugging.md#phần-b-debug-cùng-ai-tiết-kiệm-token) (debug tiết kiệm token), [skills/README.md](../skills/README.md) (cách viết skill).

## Bộ cấu hình mẫu

`templates/claude-setup/` chứa cấu hình dùng được ngay: `settings.json` (quyền + hook), các script hook, subagent `code-reviewer` / `test-writer`, rule theo đường dẫn. Cài vào dự án:

```bash
path/to/engineering-standards/scripts/setup-ai.sh /path/to/your-project
```

Script copy vào `.claude/`, tạo `CLAUDE.md` + `AGENTS.md` từ mẫu nếu chưa có, và **không ghi đè** file đã tồn tại.

## Mức độ trưởng thành

Không cần làm hết một lần. Đi từng mức, mỗi mức đều mang lại lợi ích ngay:

| Mức | Có gì | Dấu hiệu cần lên mức tiếp |
|---|---|---|
| **0. Chưa gì** | AI tự đoán mọi thứ | AI dùng sai lệnh, sai quy ước lặp lại |
| **1. Nền móng** | `CLAUDE.md` ngắn gọn; lệnh `pnpm verify` chạy lint + typecheck + test | Vẫn phải nhắc "chạy lint đi", AI sửa file không nên sửa |
| **2. Rào chắn** | Hook format/lint sau khi sửa, chặn file nhạy cảm + lệnh nguy hiểm; `permissions` trong `settings.json` | Gõ lại cùng một prompt nhiều lần cho việc lặp lại |
| **3. Quy trình** | Skill cho việc lặp lại (`/new-feature`, `/review`); subagent review độc lập; rule theo đường dẫn | AI phải đọc nhiều file để tìm symbol; copy dữ liệu từ hệ thống khác vào chat |
| **4. Kết nối** | Code intelligence (LSP); MCP tới GitHub, Sentry, DB (chỉ đọc), Figma | Repo thứ hai cần cùng bộ cấu hình |
| **5. Chia sẻ** | Đóng gói thành plugin dùng chung cho mọi repo của team | |

## Nguyên tắc chọn công cụ

Mỗi thứ giải một vấn đề riêng. Chọn đúng thứ:

| Vấn đề | Dùng | Vì sao |
|---|---|---|
| AI phải **luôn** biết (lệnh, quy ước, điều cấm) | `CLAUDE.md` | Nạp mỗi phiên |
| Quy tắc chỉ cho một phần code (API, migration, test) | `.claude/rules/` có `paths` | Chỉ nạp khi làm việc với file khớp |
| Kiến thức tham chiếu dài, quy trình nhiều bước | Skill | Chỉ nạp khi cần |
| Việc đọc nhiều, kết quả chỉ cần tóm tắt; review độc lập | Subagent | Ngữ cảnh riêng, không làm đầy phiên chính |
| Việc **phải** xảy ra mọi lần, không cần suy nghĩ | Hook | Chạy tất định; hướng dẫn trong CLAUDE.md chỉ là "lời nhờ", hook mới là "luật" |
| AI không được phép làm | `permissions.deny` + hook | Chặn thật, không phụ thuộc AI có nhớ hay không |
| Dữ liệu ở hệ thống bên ngoài | MCP | AI đọc trực tiếp thay vì bạn copy-paste |

> **Quy tắc vàng**: AI mắc cùng một lỗi **2 lần** → không sửa trong chat nữa, mà cập nhật `CLAUDE.md`, rule, skill hoặc hook để lỗi đó không lặp lại. Thứ gì **bắt buộc** đúng mọi lần → hook, không phải lời dặn.
