# Bảo mật cơ bản

Checklist tối thiểu, dựa trên [OWASP Top 10](https://owasp.org/www-project-top-ten/).

## Secrets

- ❌ Không commit secret (API key, password, private key) vào git, kể cả repo private.
- ✅ Dùng biến môi trường + secret manager. Commit `.env.example` (không có giá trị thật), ignore `.env`.
- ✅ Bật secret scanning (GitHub secret scanning, `gitleaks` ở pre-commit/CI).
- Lỡ commit secret → **thu hồi (rotate) ngay**, xoá khỏi history là chưa đủ.

## Input

- **Mọi input từ bên ngoài đều không đáng tin**: body, query, header, cookie, file upload, webhook, dữ liệu từ API khác.
- Validate bằng schema (Zod...) với whitelist field; từ chối field lạ.
- **SQL**: luôn dùng parameterized query / ORM; không nối chuỗi SQL.
- **XSS**: không render HTML thô từ user (`dangerouslySetInnerHTML`, `innerHTML`). Nếu bắt buộc → sanitize (DOMPurify).
- **Path traversal**: không dùng input user trực tiếp làm đường dẫn file.
- **Validate từ rẻ đến đắt**, dừng ngay khi gặp lỗi, để payload xấu không tốn tài nguyên của bước đắt:
  1. Có dữ liệu không, đúng content-type không.
  2. **Kích thước**: giới hạn body (ví dụ 1 MB cho JSON), độ dài chuỗi, số phần tử mảng.
  3. Ký tự và định dạng (regex, enum, email).
  4. Ràng buộc nghiệp vụ cần đọc DB (email đã tồn tại chưa, tồn kho còn không).
- API public hoặc nhạy cảm: có test **fuzz** bằng danh sách chuỗi "độc" (unicode lạ, chuỗi rất dài, ký tự điều khiển); kỳ vọng `400` chứ không phải `500` (xem [testing.md](testing.md#kỹ-thuật-nâng-cao-tuỳ-chọn)).

## Xác thực & phân quyền

- Hash mật khẩu bằng `argon2` hoặc `bcrypt`. Không tự viết crypto.
- **Kiểm tra quyền ở server cho MỌI request**, không tin vào việc UI đã ẩn nút.
- Kiểm tra quyền sở hữu tài nguyên (IDOR): user A không được đọc `/orders/:id` của user B.
- Token lưu ở cookie `HttpOnly; Secure; SameSite`, ưu tiên hơn `localStorage`.
- Rate limit cho login, OTP, các endpoint tốn tài nguyên.
- **Khoá tạm tài khoản** sau N lần đăng nhập sai liên tiếp (ví dụ 5 lần → khoá 15 phút, tăng dần), kết hợp rate limit theo IP. Mở khoá qua email hoặc khi hết thời gian; ghi log sự kiện khoá.
- **Không để lộ tài khoản có tồn tại hay không**: đăng nhập sai, quên mật khẩu, đăng ký trả cùng một thông báo và thời gian phản hồi tương đương ("Nếu email tồn tại, chúng tôi đã gửi hướng dẫn").

## Dependencies

- Chạy `npm audit` / Dependabot / Renovate; vá lỗ hổng mức high/critical trong vòng 1 sprint.
- Commit lockfile. Trong CI dùng `npm ci` (hoặc tương đương).
- Cân nhắc trước khi thêm package: còn được maintain? bao nhiêu dependency kéo theo?

## Dữ liệu & truyền tải

- HTTPS mọi nơi.
- Cấu hình security header (Helmet cho Express, `headers()` cho Next.js): CSP, HSTS, X-Content-Type-Options...
- CORS chỉ cho phép origin cụ thể, không `*` với API có credential.
- Không log dữ liệu nhạy cảm (xem [error-handling.md](error-handling.md#logging)).
- Không trả về field nhạy cảm (`passwordHash`, token nội bộ) trong response; dùng DTO/serializer.

## Dữ liệu cá nhân & tuân thủ pháp luật

Mục này chỉ là **lời nhắc**, không phải tư vấn pháp lý. Phạm vi và nghĩa vụ cụ thể phải hỏi bộ phận pháp lý.

- Dự án xử lý dữ liệu cá nhân của người dùng Việt Nam: xem các quy định hiện hành về bảo vệ dữ liệu cá nhân (Nghị định 13/2023/NĐ-CP và các văn bản thay thế/bổ sung sau đó).
- Có người dùng ở EU: GDPR. Có người dùng ở các nước khác: kiểm tra luật nước đó.
- Việc kỹ thuật thường gặp, nên tính từ đầu: liệt kê dữ liệu cá nhân đang lưu và lý do; thu thập tối thiểu; cho phép người dùng xem, sửa, xoá dữ liệu của mình; thời hạn lưu trữ; ghi nhận sự đồng ý; không đưa dữ liệu thật vào môi trường dev/test.
