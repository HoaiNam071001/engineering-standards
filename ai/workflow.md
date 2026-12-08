# Quy trình làm việc với AI

Trách nhiệm và quy tắc với code AI viết: [core/ai-assisted-coding.md](../core/ai-assisted-coding.md). File này mô tả **cách giao việc** để có kết quả tốt nhất.

## 1. Vòng làm việc chuẩn

```
1. Khám phá  → AI đọc phần code liên quan, KHÔNG sửa gì     (việc lớn: dùng subagent)
2. Kế hoạch  → AI đề xuất các bước + file sẽ sửa; bạn duyệt  (chế độ plan)
3. Làm       → từng bước nhỏ, mỗi bước chạy kiểm tra hẹp
4. Kiểm chứng → pnpm verify xanh; UI: mở trình duyệt kiểm tra; tự review diff
5. Review    → subagent code-reviewer hoặc /review; người review PR
6. Commit/PR → Conventional Commit, PR template, DoD
```

| Cỡ việc | Bỏ bước nào được |
|---|---|
| Sửa nhỏ, rõ ràng (đổi text, sửa typo, lỗi type) | Bỏ 1–2, làm thẳng |
| Tính năng vừa | Đủ các bước, kế hoạch ngắn |
| Tính năng lớn / refactor / đổi kiến trúc | Đủ các bước; chia thành nhiều PR; có thể viết ADR trước |

## 2. Mẫu giao việc

```markdown
**Mục tiêu**: <kết quả mong muốn, 1–2 câu>
**Bối cảnh**: <ticket / lý do / người dùng>
**Phạm vi**: chỉ sửa trong <folder/file>; KHÔNG đụng <...>
**Tham khảo**: làm giống <file mẫu đang có>
**Tiêu chí xong**:
- [ ] <hành vi cụ thể 1>
- [ ] Test cho <trường hợp A, B, lỗi C>
- [ ] `pnpm verify` xanh
**Hỏi lại nếu**: <điểm còn mơ hồ>
```

Điểm quan trọng nhất là **"làm giống file mẫu X"** vì AI bắt chước pattern rất tốt. Tiếp theo là **tiêu chí xong kiểm chứng được**.

## 3. Cho AI cách tự kiểm chứng

AI làm tốt nhất khi **tự biết mình đúng hay sai**:

| Loại việc | Cách kiểm chứng |
|---|---|
| Logic | Viết test trước (hoặc cùng lúc), chạy tới khi xanh |
| Type / refactor | `pnpm typecheck` |
| UI | Mở trình duyệt (MCP), so với thiết kế, kiểm tra 3 trạng thái loading/error/empty, đọc console |
| API | Gọi thử endpoint (curl / test e2e), kiểm tra định dạng lỗi |
| Bug | Test tái hiện bug đỏ trước khi sửa, xanh sau khi sửa |
| Hiệu năng | Số đo trước/sau |

Hook `verify-on-stop` ([hooks-and-permissions.md](hooks-and-permissions.md)) ép bước này tự động.

## 4. Quản lý phiên & ngữ cảnh

- **Một việc, một phiên.** Xong việc → `/clear` hoặc phiên mới.
- Phiên dài, AI bắt đầu quên quy ước → tóm tắt tiến độ vào file ghi chú, mở phiên mới với file đó.
- Việc đọc nhiều file mà chỉ cần kết luận → giao cho **subagent**.
- Kiểm tra ngữ cảnh đang dùng (Claude Code: `/context`) khi thấy chậm hoặc trả lời kém.
- Ghi chú tiết kiệm token: [core/debugging.md](../core/debugging.md#b5-khi-ai-tự-đọc-code-claude-code-cursor-agent).

## 5. Chọn model & mức suy nghĩ

| Việc | Lựa chọn |
|---|---|
| Kiến trúc, bug khó, review bảo mật, refactor lớn | Model mạnh nhất, mức suy nghĩ cao |
| Tính năng thông thường | Model mặc định |
| Tìm kiếm, tóm tắt, việc lặp lại đơn giản (subagent) | Model nhẹ, rẻ |

## 6. Làm song song

- Nhiều việc độc lập → nhiều phiên AI trên **git worktree** riêng (mỗi phiên một branch), không dùng chung thư mục.
- Mỗi worktree một PR nhỏ; không để nhiều phiên AI cùng sửa một file.

## 7. Dấu hiệu nên dừng

- AI sửa 2 lần mà vẫn sai → dừng, bổ sung thông tin/ví dụ, hoặc tự làm.
- AI đề xuất sửa file ngoài phạm vi / thêm thư viện / đổi kiến trúc mà bạn không yêu cầu → từ chối, nhắc lại phạm vi.
- AI "đoán" API thư viện → yêu cầu tra tài liệu đúng phiên bản (MCP docs) hoặc đọc type trong `node_modules`.
- Lặp lại cùng một chỉ dẫn lần thứ 2 → cập nhật CLAUDE.md / skill / hook ([README.md](README.md#nguyên-tắc-chọn-công-cụ)).
