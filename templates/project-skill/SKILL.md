---
name: new-<thing>
description: <Làm gì> khi người dùng muốn <tình huống>. Ví dụ "/new-<thing> <tham số>" hoặc "<câu tiếng Việt người dùng hay nói>".
---

# /new-<thing>

<!--
Mẫu skill cho một dự án. Copy vào `.claude/skills/<tên>/SKILL.md` của dự án.
Cách viết: engineering-standards/skills/README.md → "Cách viết skill cho dự án".
-->

Đọc `CLAUDE.md` ở root dự án trước (nếu chưa đọc trong phiên này). File đó mô tả <hợp đồng: type/schema/cấu trúc folder> mà skill này dựa vào.

## Skill này làm gì

<1–3 việc cụ thể.> Xong khi: <điều kiện hoàn thành đo được>.

**Không phải việc của skill này:** <việc X> → dùng `/update-<thing>`; <việc Y> → dùng `/complete-<thing>`.

## Các bước

1. **Lấy đầu vào** từ tham số. Thiếu thì hỏi <câu hỏi cụ thể>.
2. **Kiểm tra trùng / tồn tại**: <ví dụ folder đã có thì dừng và hỏi có muốn sửa cái cũ không>.
3. **Thu thập thông tin**: tự suy ra những gì hợp lý; chỉ hỏi khi thật sự mơ hồ. Không điền placeholder vào field tuỳ chọn, bỏ trống thì tốt hơn.
4. **Tạo / sửa file** theo <file mẫu hoặc `_template/`>. Chỉ dựng cấu trúc, không bịa nội dung.
5. **Kiểm tra**: <lệnh lint/typecheck/test hẹp>.
6. **Báo cáo**: file đã tạo/sửa, nơi kiểm tra kết quả (route, lệnh chạy), lựa chọn đã đưa ra và lý do.

## Tiêu chuẩn chất lượng

- <Tiêu chí 1, ví dụ: ngắn gọn nhưng đủ; giữ "vì sao" của mỗi quy tắc>
- <Tiêu chí 2, ví dụ: mọi so sánh X vs Y phải có minh hoạ bằng component `Compare`>

## Ràng buộc

- Không sửa <file/folder không được đụng>. Nếu có vẻ cần sửa → dừng và báo.
- Không ghi vào `_template/`.
- Không đổi trạng thái <status>; đó là việc của `/complete-<thing>`.
