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

## Xác thực & phân quyền

- Hash mật khẩu bằng `argon2` hoặc `bcrypt`. Không tự viết crypto.
- **Kiểm tra quyền ở server cho MỌI request**, không tin vào việc UI đã ẩn nút.
- Kiểm tra quyền sở hữu tài nguyên (IDOR): user A không được đọc `/orders/:id` của user B.
- Token lưu ở cookie `HttpOnly; Secure; SameSite`, ưu tiên hơn `localStorage`.
- Rate limit cho login, OTP, các endpoint tốn tài nguyên.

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
