# Definition of Done (DoD)

Một task/ticket chỉ được chuyển sang **Done** khi đạt **tất cả** các mục áp dụng được dưới đây.
"Code xong trên máy em" chưa phải là xong.

## Code

- [ ] Đáp ứng đủ tiêu chí chấp nhận (acceptance criteria) của ticket
- [ ] Theo bộ chuẩn: [core/](../core/) + stack liên quan
- [ ] Không còn `console.log`, code comment-out, `TODO` không có ticket
- [ ] Lint, format, typecheck xanh

## Test

- [ ] Có test cho logic mới / bug fix ([core/testing.md](../core/testing.md))
- [ ] Toàn bộ test trong CI xanh
- [ ] Đã tự kiểm tra thủ công luồng chính và các trạng thái loading / error / empty

## Review & merge

- [ ] PR được ít nhất 1 người approve, mọi comment bắt buộc đã xử lý
- [ ] Đã merge vào `main`

## Triển khai

- [ ] Đã deploy và kiểm tra trên **staging**
- [ ] Migration DB (nếu có) chạy thành công, tương thích ngược
- [ ] Biến môi trường mới đã được thêm vào mọi môi trường + `.env.example`
- [ ] Feature flag (nếu có) đã cấu hình đúng ([core/feature-flags.md](../core/feature-flags.md))

## Tài liệu & vận hành

- [ ] Cập nhật README / tài liệu API (OpenAPI) / ADR nếu có thay đổi tương ứng
- [ ] Có log / metric / alert cho tính năng quan trọng
- [ ] Text hiển thị đã đưa vào i18n ([core/i18n.md](../core/i18n.md))
- [ ] Đạt yêu cầu accessibility cơ bản cho UI mới ([core/accessibility.md](../core/accessibility.md))

## Với bug fix

- [ ] Có test tái hiện bug (đỏ trước khi sửa, xanh sau khi sửa)
- [ ] Ghi nguyên nhân gốc trong mô tả PR
