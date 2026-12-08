# Accessibility (a11y)

Mục tiêu: đạt **WCAG 2.2 mức AA**. Accessibility giúp người khuyết tật, người dùng bàn phím, người dùng mắt kém, và cũng giúp SEO, test tự động dễ hơn.

## 1. Quy tắc bắt buộc

### Cấu trúc & ngữ nghĩa
- Dùng **thẻ HTML đúng nghĩa**: `button` để bấm, `a` để điều hướng, `nav`, `main`, `header`, `footer`, `ul/li`, `table` cho dữ liệu bảng.
- ❌ `<div onClick>` làm nút. Nếu bắt buộc, phải có `role="button"`, `tabIndex={0}`, xử lý `Enter`/`Space`. Thực tế: dùng `<button>`.
- Mỗi trang có **một `h1`**; heading theo thứ tự (`h2` → `h3`), không nhảy cấp để lấy cỡ chữ.
- `lang="vi"` trên thẻ `html`.

### Bàn phím
- Mọi chức năng dùng được bằng bàn phím (Tab, Shift+Tab, Enter, Space, Esc, phím mũi tên trong menu/list).
- **Focus luôn nhìn thấy được**; không `outline: none` mà không có style thay thế (`:focus-visible`).
- Modal/dialog: bẫy focus bên trong, `Esc` để đóng, trả focus về nút đã mở.
- Thứ tự Tab theo thứ tự hiển thị; không dùng `tabIndex` > 0.

### Hình ảnh & media
- Ảnh có nội dung: `alt` mô tả ý nghĩa. Ảnh trang trí: `alt=""`.
- Icon-only button có tên: `<button aria-label="Đóng">`.
- Video có phụ đề; không tự phát âm thanh.

### Form
- Mọi input có `<label>` liên kết (`htmlFor`); placeholder không thay label.
- Lỗi liên kết với input (`aria-invalid`, `aria-describedby`), không chỉ báo bằng màu ([stacks/react/forms.md](../stacks/react/forms.md#3-hiển-thị-lỗi)).
- Nhóm radio/checkbox dùng `fieldset` + `legend`.

### Màu & hiển thị
- Độ tương phản chữ/nền ≥ **4.5:1** (chữ lớn ≥ 3:1); thành phần UI (viền input, icon) ≥ 3:1.
- Không truyền đạt thông tin **chỉ bằng màu** (trạng thái lỗi/thành công phải có icon hoặc chữ).
- Zoom 200% không vỡ layout; hỗ trợ màn hình rộng 320px.
- Tôn trọng `prefers-reduced-motion`: tắt/giảm animation lớn.

### Nội dung động
- Thông báo (toast, kết quả tìm kiếm cập nhật) dùng vùng `aria-live="polite"`.
- Trạng thái loading có text cho trình đọc màn hình (`aria-busy`, hoặc text ẩn "Đang tải").

## 2. Dùng nền tảng có sẵn a11y

Component phức tạp (dialog, dropdown, combobox, tabs, tooltip, date picker) **không tự viết từ đầu**. Dùng Radix UI / shadcn/ui / React Aria, vì đã xử lý bàn phím, focus, ARIA đúng chuẩn.

## 3. Kiểm tra

| Cách | Khi nào |
|---|---|
| `eslint-plugin-jsx-a11y` | Mọi lúc (đã cấu hình ở [stacks/react/tooling.md](../stacks/react/tooling.md)) |
| Testing Library query theo role/label | Khi viết test: query được bằng role là dấu hiệu tốt |
| `@axe-core/playwright` trong E2E | CI, cho các trang chính |
| Lighthouse Accessibility ≥ 95 | Trang public |
| **Thử tay bằng bàn phím** (rút chuột) | Mỗi UI mới trước khi tạo PR |
| Trình đọc màn hình (VoiceOver, NVDA) | Luồng quan trọng, định kỳ |

```ts
// e2e/a11y.spec.ts
import AxeBuilder from '@axe-core/playwright';

test('trang đơn hàng không có lỗi a11y nghiêm trọng', async ({ page }) => {
  await page.goto('/orders');
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa']).analyze();
  expect(results.violations).toEqual([]);
});
```
