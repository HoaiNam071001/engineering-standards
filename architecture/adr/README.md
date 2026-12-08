# Architecture Decision Records (ADR)

ADR ghi lại **một quyết định kiến trúc quan trọng**: bối cảnh, lựa chọn, lý do và hệ quả. Nhờ đó 1 năm sau vẫn biết *vì sao* hệ thống như vậy.

## Khi nào viết ADR

- Chọn / đổi framework, database, ngôn ngữ, cloud.
- Đổi kiến trúc (tách service, thêm queue, đổi cách auth).
- Quyết định đi ngược với bộ chuẩn này.
- Bất cứ quyết định nào khó đảo ngược hoặc gây tranh luận.

## Cách viết

1. Copy [0000-template.md](0000-template.md) thành `NNNN-tieu-de-ngan.md` (số tăng dần).
2. Điền nội dung, mở PR để team review.
3. ADR đã `Accepted` thì **không sửa nội dung**. Muốn đổi → viết ADR mới, đánh dấu ADR cũ là `Superseded by NNNN`.

Trong dự án, đặt ADR tại `docs/adr/`.

## Danh sách ADR của bộ chuẩn

| # | Tiêu đề | Trạng thái |
|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Ghi lại quyết định kiến trúc bằng ADR | Accepted |
