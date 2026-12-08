# Đóng góp & mở rộng bộ chuẩn

Bộ chuẩn này là tài liệu sống. Ai thấy chỗ chưa hợp lý thì mở PR, đừng chỉ phàn nàn.

## Thêm một stack mới

```bash
./scripts/new-stack.sh <tên-stack>      # ví dụ: vue, react-native, nestjs, python
```

Script sẽ:
1. Copy `stacks/_template/` thành `stacks/<tên-stack>/`.
2. Thay placeholder `{{STACK}}` bằng tên stack.
3. Thêm một dòng vào bảng "Danh sách stack" trong `README.md`.

Sau đó bạn điền nội dung vào các file:

| File | Nội dung |
|---|---|
| `README.md` | Phạm vi stack, stack phụ thuộc (ví dụ react phụ thuộc typescript), checklist nhanh, nguồn tham khảo |
| `coding-style.md` | Quy tắc viết code riêng của stack |
| `project-structure.md` | Cấu trúc thư mục chuẩn + giải thích |
| `tooling.md` | Cấu hình lint/format/test/CI copy-paste được |

### Quy tắc khi viết chuẩn

- **Mỗi quy tắc phải có lý do.** "Vì sao" quan trọng hơn "làm gì".
- **Có ví dụ ✅ / ❌** cho quy tắc không hiển nhiên.
- **Ưu tiên tự động hoá.** Nếu một quy tắc ép được bằng linter thì ghi cấu hình linter, đừng chỉ viết văn.
- **Không lặp lại `core/`.** Chỉ ghi điều riêng của stack, link về `core/` khi cần.
- **Dẫn nguồn** khi lấy từ style guide bên ngoài.

## Sửa một quy tắc đã có

1. Mở PR, mô tả rõ: quy tắc cũ, quy tắc mới, lý do.
2. Nếu thay đổi ảnh hưởng nhiều dự án (ví dụ đổi kiến trúc), viết thêm ADR trong `architecture/adr/`.
3. Cần ít nhất 1 người approve.

## Quy ước cho chính repo này

- Commit theo [core/git.md](core/git.md) (Conventional Commits), ví dụ `docs(react): thêm quy tắc custom hook`.
- File Markdown dùng tiếng Việt, giữ thuật ngữ kỹ thuật bằng tiếng Anh.
- Tên file/folder: `kebab-case`.
