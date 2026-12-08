# react: Styling & design token

Chuẩn mặc định: **Tailwind CSS** + design token + component từ shadcn/ui. Nếu dự án dùng CSS Modules, áp dụng cùng nguyên tắc token.

## 1. Design token: nguồn duy nhất cho màu, khoảng cách, font

Không dùng giá trị thô trong component. Mọi giá trị lấy từ token:

```css
/* src/styles/globals.css: token dạng CSS variable, hỗ trợ dark mode */
@import "tailwindcss";

@theme {
  --color-primary: oklch(0.55 0.2 260);
  --color-primary-foreground: oklch(0.98 0 0);
  --color-danger: oklch(0.58 0.22 27);
  --color-surface: oklch(1 0 0);
  --color-muted: oklch(0.96 0 0);
  --radius-md: 0.5rem;
  --font-sans: "Inter", system-ui, sans-serif;
}

.dark {
  --color-surface: oklch(0.18 0 0);
  --color-muted: oklch(0.25 0 0);
}
```

> Cú pháp `@theme` dành cho Tailwind v4. Với v3, khai báo trong `tailwind.config` (`theme.extend.colors`).

### Đặt tên token theo **vai trò**, không theo màu

| ❌ | ✅ |
|---|---|
| `blue-500`, `red`, `gray-light` | `primary`, `danger`, `surface`, `muted`, `border` |

Đổi brand color chỉ cần sửa token, không phải sửa từng component.

## 2. Không dùng giá trị tuỳ ý (arbitrary value)

```tsx
// ❌
<div className="mt-[13px] w-[347px] text-[#1a73e8] text-[15px]">

// ✅ dùng thang có sẵn và token
<div className="mt-3 w-full max-w-sm text-primary text-sm">
```

Ngoại lệ hiếm (căn chỉnh theo asset bên ngoài) → comment lý do. Giá trị lặp lại ở nơi thứ 2 → thêm vào token.

## 3. Breakpoint & responsive

- **Mobile-first**: viết style cho mobile trước, thêm `sm:`, `md:`, `lg:` cho màn lớn.
- Chỉ dùng breakpoint chuẩn của Tailwind (`sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1536); không tự thêm breakpoint lẻ.
- Kiểm tra tối thiểu ở 375px, 768px, 1280px.

## 4. Gộp class & variant

```ts
// src/lib/utils.ts
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
```

Component có nhiều biến thể → `class-variance-authority` (cva), không nối chuỗi điều kiện:

```ts
const buttonVariants = cva('inline-flex items-center rounded-md font-medium focus-visible:outline-2', {
  variants: {
    variant: { primary: 'bg-primary text-primary-foreground', danger: 'bg-danger text-white', ghost: 'bg-transparent' },
    size: { sm: 'h-8 px-3 text-sm', md: 'h-10 px-4', lg: 'h-12 px-6 text-lg' },
  },
  defaultVariants: { variant: 'primary', size: 'md' },
});
```

## 5. Quy tắc khác

- Thứ tự class tự động bằng `prettier-plugin-tailwindcss` (không sắp tay).
- `className` dài > ~10 class hoặc lặp lại → tách component hoặc variant, **không** dùng `@apply` tràn lan.
- Component dùng chung nhận prop `className` và gộp bằng `cn()` để nơi dùng tuỳ chỉnh được.
- Component dùng chung không đặt `margin` ngoài ([components.md](components.md#4-thiết-kế-api-cho-component-dùng-chung)).
- **Dark mode**: dùng token, không viết `dark:bg-gray-900` rải rác; kiểm tra cả hai chế độ.
- Inline `style` chỉ cho giá trị động tính lúc chạy (vị trí, phần trăm tiến độ).
- `z-index` dùng thang có tên (token `z-dropdown`, `z-modal`, `z-toast`), không `z-[9999]`.
- Animation tôn trọng `motion-reduce:` ([core/accessibility.md](../../core/accessibility.md#màu--hiển-thị)).
