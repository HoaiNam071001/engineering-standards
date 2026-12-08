# 0001. Ghi lại quyết định kiến trúc bằng ADR

- **Trạng thái**: Accepted
- **Ngày**: 2026-12-08

## Bối cảnh

Các quyết định kiến trúc thường chỉ nằm trong đầu một vài người hoặc rải rác trong chat. Khi người đó rời đi hoặc thời gian trôi qua, team không còn biết vì sao hệ thống được thiết kế như vậy, dẫn tới quyết định lại từ đầu hoặc phá vỡ giả định cũ.

## Các lựa chọn đã cân nhắc

1. **Không ghi lại**: nhanh, nhưng mất tri thức.
2. **Wiki / Confluence**: dễ viết, nhưng tách khỏi code, hay lỗi thời và không được review.
3. **ADR dạng Markdown trong repo**: đi cùng code, được review qua PR, có lịch sử git.

## Quyết định

Dùng ADR dạng Markdown, lưu trong `docs/adr/` của mỗi dự án (và `architecture/adr/` cho bộ chuẩn chung), theo mẫu [0000-template.md](0000-template.md).

## Hệ quả

- **Tích cực**: có lịch sử quyết định, onboard người mới nhanh hơn, tranh luận có cấu trúc.
- **Tiêu cực**: tốn thêm thời gian viết cho mỗi quyết định lớn.
