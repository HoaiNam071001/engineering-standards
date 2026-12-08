# Code viết cùng AI

AI (Claude, Copilot, Cursor...) giúp viết nhanh hơn, nhưng **người commit chịu trách nhiệm** cho mọi dòng code, như thể tự viết.
Tiết kiệm token khi debug: xem [debugging.md](debugging.md#phần-b-debug-cùng-ai-tiết-kiệm-token).
Thiết lập công cụ AI (CLAUDE.md, hook, skill, subagent, MCP) và quy trình giao việc: xem [ai/](../ai/README.md).

## 1. Trách nhiệm

- **Hiểu từng dòng trước khi commit.** Không giải thích được đoạn code làm gì → không commit.
- Code do AI viết **phải theo đúng bộ chuẩn này** như code tự viết; reviewer không nới lỏng vì "AI viết".
- Không ghi "AI viết" để né trách nhiệm trong review. Có thể ghi chú trong PR nếu phần lớn được sinh tự động, để reviewer chú ý hơn.

## 2. Bắt buộc khi dùng code AI

| Quy tắc | Lý do |
|---|---|
| **Có test**, và đã chạy test thấy xanh | AI hay viết code "trông đúng" nhưng sai edge case |
| Kiểm tra API/thư viện **có thật** và đúng phiên bản | AI có thể bịa hàm, option, hoặc dùng API cũ |
| Kiểm tra lại phần **bảo mật**: validate input, phân quyền, SQL, XSS | AI hay bỏ qua kiểm tra quyền |
| Kiểm tra **không thêm dependency** ngoài ý muốn | Xem [dependencies.md](dependencies.md) |
| Diff **đúng phạm vi** yêu cầu | AI hay "tiện tay" sửa/refactor chỗ khác |
| Không để lại code thừa: comment giải thích hiển nhiên, `console.log`, hàm không dùng | Làm bẩn codebase |
| Không có code trùng lặp với cái đã có sẵn trong dự án | AI không biết bạn đã có `formatCurrency` |

## 3. Không đưa vào prompt

- ❌ Secret, API key, token, mật khẩu, file `.env`
- ❌ Dữ liệu cá nhân của khách hàng, dữ liệu production thật
- ❌ Code/tài liệu mà hợp đồng hoặc chính sách công ty không cho phép chia sẻ
- Chỉ dùng công cụ AI đã được công ty phê duyệt cho mã nguồn của công ty.

## 4. Cách làm việc hiệu quả

1. **Cho AI ngữ cảnh đúng**: `CLAUDE.md` của dự án ([templates/CLAUDE.template.md](../templates/CLAUDE.template.md)) + skill [engineering-standards](../skills/engineering-standards/SKILL.md).
2. **Chia nhỏ yêu cầu**: một việc, một phạm vi rõ ràng ("thêm filter theo trạng thái vào `OrderTable`"), không phải "làm trang đơn hàng".
3. **Lên kế hoạch trước với việc lớn**: yêu cầu AI đề xuất các bước và file sẽ sửa, duyệt xong mới cho viết.
4. **Yêu cầu test trước hoặc cùng lúc** với code.
5. **Tự review diff** như review PR của người khác ([code-review.md](code-review.md)) trước khi commit.
6. Kết quả sai 2 lần → dừng, bổ sung thông tin hoặc tự làm; đừng lặp lại cùng một yêu cầu.
7. **AI dựng cấu trúc, người cung cấp nội dung nghiệp vụ.** Không để AI tự bịa quy tắc nghiệp vụ, số liệu, nội dung tài liệu hay dữ liệu mẫu trông như thật. Yêu cầu mơ hồ thì AI phải hỏi lại, không đoán. Ghi quy tắc này vào `CLAUDE.md` và skill của dự án.
8. **Việc lặp lại → viết skill cho dự án** (ví dụ `/new-module`, `/complete-module`) để AI làm đúng quy trình mỗi lần ([skills/README.md](../skills/README.md#cách-viết-skill-cho-dự-án)).

## 5. Khi nào không nên dùng AI để sinh code

- Logic bảo mật cốt lõi (xác thực, mã hoá, phân quyền) nếu bạn chưa đủ hiểu để review.
- Migration xoá/đổi dữ liệu production.
- Khi bạn đang học một khái niệm mới và cần tự hiểu nó.

## 6. Review PR có nhiều code sinh tự động

Reviewer chú ý thêm:
- Hàm/option thư viện có thật không?
- Có xử lý lỗi thật hay chỉ `catch` rồi log?
- Test có kiểm tra hành vi thật, hay chỉ "mock rồi assert mock được gọi"?
- Có file mới trùng chức năng với file sẵn có?
