---
paths:
  - "src/components/**"
  - "src/features/**/components/**"
  - "src/app/**/*.tsx"
---

# Component rules (engineering-standards/stacks/react/)

- Component ≤ 150 dòng (tối đa 250); một component export chính mỗi file; named export (trừ file framework yêu cầu).
- Trước khi viết mới: tìm component dùng chung có sẵn (bảng trong CLAUDE.md). UI lặp ở nơi thứ 2 → tách component.
- `src/components/` không import từ `features/`, không gọi API, không chứa nghiệp vụ.
- Dữ liệu server dùng TanStack Query (hoặc Server Component); không `useEffect` + `fetch`.
- Đủ trạng thái loading / error / empty.
- Không hardcode: text → i18n, route → `ROUTES`, màu/khoảng cách → token; không giá trị Tailwind tuỳ ý.
- Có SSR/SSG: không `Date.now()`, `Math.random()`, `window` trong render.
- a11y: thẻ đúng nghĩa, label cho input, điều khiển được bằng bàn phím.
