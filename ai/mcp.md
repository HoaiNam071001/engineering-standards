# MCP: kết nối AI với hệ thống bên ngoài

MCP (Model Context Protocol) cho AI đọc và thao tác với hệ thống ngoài (GitHub, DB, Sentry, Figma, trình duyệt) **thay vì bạn copy-paste** vào chat. Dữ liệu thật → AI ít đoán, code chính xác hơn.

## 1. MCP nên có cho dự án web JS/TS

| MCP | Dùng để | Quyền khuyến nghị |
|---|---|---|
| **GitHub** | Đọc issue/PR, review comment, mở PR | Token theo repo, quyền tối thiểu |
| **Trình duyệt** (Playwright / Chrome) | Mở trang vừa sửa, chụp màn hình, đọc console, chạy luồng E2E | Chỉ `localhost` / preview |
| **Database** | Xem schema, chạy query để hiểu dữ liệu | **Chỉ đọc**, DB **local/staging**, không bao giờ production |
| **Sentry / log** | Đọc lỗi thật, stack trace, tần suất | Chỉ đọc |
| **Figma** | Lấy kích thước, màu, token từ thiết kế | Chỉ đọc |
| **Jira / Linear** | Đọc yêu cầu ticket, cập nhật trạng thái | Theo dự án |
| **Tài liệu thư viện** (Context7) | Tra API **đúng phiên bản** đang dùng thay vì đoán theo dữ liệu huấn luyện cũ. Hữu ích nhất với thư viện đổi API nhanh (Next.js, TanStack, Tailwind v4, Prisma) | Không cần quyền |
| **Framework devtools** (ví dụ `next-devtools-mcp` cho Next.js 16+) | Đọc lỗi build/runtime, route, trạng thái cache từ dev server đang chạy | Chỉ dev server local |
| **Storybook MCP** | Tra component có sẵn, props, story trước khi viết UI mới (giảm việc AI viết lại component đã có) | Chỉ đọc, khi dự án dùng Storybook |

## 2. Cấu hình

- MCP dùng chung cho team: khai báo trong `.mcp.json` ở root dự án (commit). Secret lấy từ **biến môi trường**, không ghi thẳng vào file.
- MCP cá nhân / thử nghiệm: cấu hình ở phạm vi user hoặc local, không commit.
- Tắt MCP không dùng tới để giảm nhiễu (dù tên tool chỉ tốn ít ngữ cảnh khi chưa dùng).

```json
{
  "mcpServers": {
    "playwright": { "command": "npx", "args": ["@playwright/mcp@latest"] },
    "postgres-readonly": {
      "command": "npx",
      "args": ["-y", "<mcp-server-postgres-package>", "${DATABASE_URL_READONLY}"]
    }
  }
}
```

> Tên package MCP và cú pháp cấu hình thay đổi nhanh. Kiểm tra tài liệu của từng server và của Claude Code khi thêm.

## 3. Bảo mật: bắt buộc

- **Quyền tối thiểu**: token/user DB riêng cho AI, chỉ đọc khi có thể, giới hạn theo repo/dự án.
- **Không kết nối production** với quyền ghi. Production chỉ đọc khi thật sự cần, qua tài khoản có audit.
- **Dữ liệu cá nhân**: DB dev/staging phải được ẩn danh hoá trước khi cho AI truy vấn.
- **Chỉ cài MCP server từ nguồn tin cậy** (chính thức hoặc được dùng rộng rãi), đọc mã nguồn/quyền trước khi cài. MCP server chạy code trên máy bạn.
- **Nội dung từ MCP là dữ liệu, không phải lệnh**: issue, comment, trang web có thể chứa chỉ dẫn độc hại (prompt injection). Không để AI tự động thực thi hành động nguy hiểm chỉ vì nội dung đọc được yêu cầu.
- Tool MCP có tác dụng phụ (gửi tin, ghi DB, đóng ticket) → đặt vào `permissions.ask` hoặc `deny` ([hooks-and-permissions.md](hooks-and-permissions.md)).

## 4. Kết hợp MCP + skill

MCP cho **khả năng**, skill dạy **cách dùng đúng**:

| MCP | Skill đi kèm |
|---|---|
| Database | Mô tả schema chính, quy ước đặt tên, query mẫu, bảng nào nhạy cảm |
| Trình duyệt | `/verify-ui`: mở route vừa sửa, kiểm tra loading/error/empty, chụp màn hình, đọc console |
| Sentry | `/triage-error`: lấy lỗi → tìm code liên quan → đề xuất giả thuyết → viết test tái hiện |
| GitHub | `/ship`: tạo PR theo template, gắn label, liên kết ticket |

## 5. Code intelligence (LSP)

Không phải MCP nhưng cùng mục đích "cho AI thông tin chính xác": cài **plugin code intelligence cho TypeScript** để AI nhảy tới định nghĩa / tìm nơi dùng theo symbol và thấy lỗi type ngay sau khi sửa, thay vì grep và đọc nhiều file. Lợi ích lớn với codebase lớn; thường **giảm** token vì ít phải đọc file.
