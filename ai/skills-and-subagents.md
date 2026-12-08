# Skill & Subagent

| | Skill | Subagent |
|---|---|---|
| Là gì | Kiến thức / quy trình được nạp vào ngữ cảnh khi cần | "Nhân viên" chạy riêng với ngữ cảnh riêng, trả về bản tóm tắt |
| Ngữ cảnh | Thêm vào phiên đang làm | Cửa sổ ngữ cảnh riêng, phiên chính chỉ nhận kết quả |
| Hợp với | Style guide, checklist, quy trình nhiều bước (`/release`, `/new-feature`) | Tìm kiếm rộng, đọc nhiều file, review độc lập, việc song song |
| Kết hợp | Skill có thể gọi subagent | Subagent có thể nạp sẵn skill (`skills:`) |

## Phần A: Skill

Cách viết chi tiết: [skills/README.md](../skills/README.md#cách-viết-skill-cho-dự-án) · Mẫu: [templates/project-skill/SKILL.md](../templates/project-skill/SKILL.md).

### Skill nên có cho dự án JS/TS

| Skill | Loại | Làm gì |
|---|---|---|
| `engineering-standards` | Tham chiếu | Áp dụng bộ chuẩn này (có sẵn trong `skills/`) |
| `/new-feature <tên>` | Hành động | Dựng folder feature theo `project-structure.md`, file `index.ts`, test rỗng |
| `/new-endpoint` | Hành động | Controller + DTO + service + test theo `api-design.md` |
| `/review` | Hành động | Review diff hiện tại theo `core/code-review.md` (gọi subagent `code-reviewer`) |
| `/fix-lint` | Hành động | Sửa lỗi lint/type theo quy tắc của dự án (dùng cùng hook lint) |
| `/ship` | Hành động | Kiểm tra DoD → commit Conventional Commit → mở PR với template |

### Quy tắc

- **`description` quyết định skill có được dùng đúng lúc không.** Nêu rõ *khi nào* dùng + ví dụ câu nói thật của người dùng. Mô tả mơ hồ hoặc chồng chéo → AI chọn nhầm skill.
- **Skill có tác dụng phụ** (deploy, gửi tin nhắn, mở PR) → đặt `disable-model-invocation: true` để chỉ chạy khi người dùng gọi tên, đồng thời tiết kiệm ngữ cảnh.
- Skill nội dung dài → tách file tham chiếu trong cùng folder, SKILL.md chỉ trỏ tới.
- Skill dùng chung nhiều repo → đóng gói thành **plugin**.

## Phần B: Subagent

File: `.claude/agents/<tên>.md` (commit để cả team dùng). Mẫu: `templates/claude-setup/dot-claude/agents/`.

```markdown
---
name: code-reviewer
description: Review code changes against the team's engineering standards. Use proactively after finishing a feature or before opening a PR.
tools: Read, Grep, Glob, Bash
model: sonnet
---

Bạn là reviewer. Đọc diff (`git diff main...HEAD`), đối chiếu với ... và trả về danh sách vấn đề theo mức độ ...
```

### Subagent nên có

| Subagent | Công cụ | Model | Dùng khi |
|---|---|---|---|
| `code-reviewer` | Chỉ đọc + `git diff` | mạnh | Trước khi mở PR; review với "mắt mới", không bị ảnh hưởng bởi quá trình viết code |
| `test-writer` | Đọc + ghi file test + chạy test | trung bình | Viết test cho code vừa xong, chạy cho tới khi xanh |
| `explorer` (có sẵn trong Claude Code) | Chỉ đọc | nhẹ | Tìm "X được dùng ở đâu", khảo sát codebase lạ |
| `security-auditor` | Chỉ đọc | mạnh | Thay đổi liên quan auth, thanh toán, upload, phân quyền |

### Quy tắc

- **Giới hạn `tools`** theo nhiệm vụ: reviewer/auditor chỉ đọc (`Read, Grep, Glob`), không có quyền sửa file.
- **Chọn model theo độ khó**: việc nhẹ (tìm kiếm, tóm tắt) dùng model rẻ; review, bảo mật dùng model mạnh.
- **Giao việc đầy đủ ngữ cảnh**: subagent bắt đầu với ngữ cảnh mới, **không thấy** cuộc hội thoại của bạn. Lời giao việc phải nêu: mục tiêu, file liên quan, tiêu chí xong, định dạng kết quả.
- **Nhắc lại quy tắc bắt buộc** trong system prompt của subagent hoặc lời giao việc; không trông chờ subagent tự áp dụng CLAUDE.md.
- **Kết quả trả về ngắn, có cấu trúc** (danh sách vấn đề kèm `file:dòng`), không phải log dài.
- `description` ngắn, nêu rõ khi nào dùng; thêm "use proactively" nếu muốn Claude tự giao việc.
- Việc lớn có thể chạy song song nhiều subagent (ví dụ review bảo mật + hiệu năng + style cùng lúc).

## Khi nào **không** cần

- Việc nhỏ, một file → làm thẳng trong phiên chính.
- Quy tắc ngắn cần luôn áp dụng → CLAUDE.md / rule, không cần skill.
- Việc tất định (format, lint) → hook, không cần skill hay subagent.
