# Nợ kỹ thuật (Tech debt)

Nợ kỹ thuật là chấp nhận được nếu **có chủ đích, được ghi lại và được trả**. Nợ vô hình mới là nguy hiểm.

## 1. Ghi nhận

Mọi khoản nợ được tạo ticket với nhãn `tech-debt`, gồm:

| Trường | Nội dung |
|---|---|
| Mô tả | Vấn đề là gì, nằm ở đâu (file/module) |
| Ảnh hưởng | Gây chậm phát triển, bug, hiệu năng, bảo mật? Mức: cao / trung bình / thấp |
| Nguyên nhân | Chạy deadline, thiếu hiểu biết lúc đó, yêu cầu thay đổi, thư viện cũ |
| Đề xuất xử lý | Hướng sửa + ước lượng công |
| Liên kết | `TODO(…, TICKET)` trong code, ADR, PR liên quan |

Nguồn phát sinh cần ghi lại: `TODO`/`FIXME` ([core/documentation.md](../core/documentation.md#3-todo--fixme)), feature flag quá hạn ([core/feature-flags.md](../core/feature-flags.md#5-dọn-flag-quan-trọng-nhất)), dependency major cũ, quy tắc ESLint đang tắt tạm, file vượt giới hạn dòng, test flaky, cảnh báo hiệu năng.

## 2. Ưu tiên

| Ưu tiên | Tiêu chí | Xử lý |
|---|---|---|
| 🔴 Cao | Lỗ hổng bảo mật, gây bug lặp lại, chặn tính năng sắp làm | Sprint hiện tại / tiếp theo |
| 🟡 Trung bình | Làm chậm phát triển ở phần hay sửa | Trong quỹ thời gian định kỳ |
| 🟢 Thấp | Ở phần ít đụng tới | Trả khi tiện (Boy Scout Rule) |

Nợ ở phần code **hay thay đổi** đáng trả trước nợ ở phần code ít ai đụng.

## 3. Trả nợ

- Dành **~15–20% công suất mỗi sprint** cho tech debt (thống nhất với PM).
- **Boy Scout Rule**: sửa nợ nhỏ ngay khi đang làm việc ở đó ([core/principles.md](../core/principles.md#9-boy-scout-rule)).
- Nợ lớn (đổi kiến trúc, nâng cấp framework) → lên kế hoạch như một tính năng, có ADR, chia nhiều PR nhỏ.
- Refactor để PR riêng, không trộn với tính năng.
- **Chuyển hàng loạt sang pattern mới bằng codemod** khi một thay đổi lặp lại ở hàng chục file trở lên (đổi tên API, đổi cách import, nâng cấp framework):
  - Công cụ: [jscodeshift](https://github.com/facebook/jscodeshift), [ts-morph](https://ts-morph.com/), [ast-grep](https://ast-grep.github.io/); framework thường có codemod sẵn (`npx @next/codemod`, `npx react-codemod`).
  - Codemod chạy trên AST nên an toàn hơn tìm-thay thế bằng regex, và chạy lại được khi có code mới viết theo kiểu cũ.
  - Một PR chỉ chứa kết quả codemod (+ sửa tay phần codemod không xử lý được, tách commit riêng), để review dễ.
  - Sau khi chuyển xong, thêm **rule lint** chặn pattern cũ để nó không quay lại.

## 4. Theo dõi

- Rà danh sách `tech-debt` mỗi tháng: đóng cái đã xong, đánh giá lại ưu tiên.
- Chỉ số tham khảo: số ticket tech-debt mở, số `TODO` trong code, số rule ESLint đang tắt, số dependency major lạc hậu, số file vượt giới hạn dòng.
- Công cụ phát hiện: `knip` (code/dependency không dùng), `dependency-cruiser` (vi phạm ranh giới module), SonarQube/CodeScene (độ phức tạp, điểm nóng).
