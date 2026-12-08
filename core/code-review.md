# Code Review

Dựa trên [google/eng-practices](https://github.com/google/eng-practices).

## Mục tiêu

Code review để **cải thiện sức khoẻ tổng thể của codebase** theo thời gian, không phải để tìm code hoàn hảo.
**Approve khi PR làm codebase tốt hơn**, kể cả khi chưa hoàn hảo.

## Người tạo PR

- **PR nhỏ**: dưới ~400 dòng thay đổi. PR lớn → tách (refactor riêng, feature riêng).
- **Một PR, một mục đích.**
- Tự review diff của mình trước khi nhờ người khác.
- Mô tả PR có: **cái gì** thay đổi, **vì sao**, **cách test**, ảnh chụp/video nếu có UI.
- CI phải xanh trước khi request review.
- Trả lời mọi comment: sửa, hoặc giải thích vì sao không sửa.

## Người review

- Review trong vòng **1 ngày làm việc**.
- Comment về **code**, không về **người**: "Hàm này có thể…", không phải "Bạn lại…".
- Đánh dấu mức độ để người tạo PR biết cái gì bắt buộc:

| Tiền tố | Ý nghĩa |
|---|---|
| *(không có)* | Bắt buộc sửa trước khi merge |
| `nit:` | Chi tiết nhỏ, sửa hay không tuỳ tác giả |
| `suggestion:` | Gợi ý cách khác, không bắt buộc |
| `question:` | Hỏi để hiểu, không yêu cầu thay đổi |
| `praise:` | Khen chỗ làm tốt (nên dùng!) |

- Cái gì linter/formatter bắt được thì **đừng comment tay**; hãy thêm rule vào config.

## Checklist review

**Thiết kế**
- [ ] Thay đổi có nằm đúng chỗ trong kiến trúc? (xem [architecture/](../architecture/))
- [ ] Có over-engineering hay abstraction thừa không?

**Đúng đắn**
- [ ] Logic đúng với yêu cầu? Edge case: rỗng, null, số âm, trùng lặp, đồng thời?
- [ ] Lỗi được xử lý đúng? (xem [error-handling.md](error-handling.md))

**Dễ đọc**
- [ ] Tên rõ nghĩa? (xem [naming.md](naming.md))
- [ ] Hàm ngắn, một việc? Comment giải thích "vì sao" ở chỗ khó?

**Tổ chức code** (xem [code-organization.md](code-organization.md))
- [ ] File ≤ 300 dòng, component ≤ 250 dòng, hàm ≤ 50 dòng?
- [ ] Có component/hàm bị copy-paste thay vì tách dùng chung? Đã kiểm tra xem có sẵn bản shared chưa?
- [ ] Có hardcode số, route, endpoint, trạng thái, text, màu thay vì constants / i18n / token?

**Test**
- [ ] Có test cho logic mới / bug fix? Test có thực sự kiểm tra hành vi?

**Bảo mật & hiệu năng**
- [ ] Input được validate? Phân quyền đúng? Không lộ secret? (xem [security.md](security.md))
- [ ] Có N+1 query, vòng lặp nặng, re-render thừa?

**Khác**
- [ ] Có cần cập nhật tài liệu, migration, biến môi trường, ADR?
