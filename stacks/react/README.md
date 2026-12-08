# react

> Phạm vi: ứng dụng React SPA (Vite). Quy tắc component/hook ở đây cũng áp dụng cho [nextjs](../nextjs/).

**Dùng kèm**: [core/](../../core/) · [javascript](../javascript/) · [typescript](../typescript/) · [architecture/frontend.md](../../architecture/frontend.md)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Component, props, hooks, state, styling, test |
| [components.md](components.md) | Chia nhỏ component, khi nào tách ra dùng chung, thiết kế component shared |
| [async-data.md](async-data.md) | Race condition, debounce, chống submit 2 lần, optimistic update, query key |
| [forms.md](forms.md) | Form, thời điểm validate, hiển thị lỗi, câu chữ thông báo |
| [styling.md](styling.md) | Design token, Tailwind, breakpoint, variant, dark mode |
| [project-structure.md](project-structure.md) | Cấu trúc feature-based (bulletproof-react) |
| [tooling.md](tooling.md) | Vite, ESLint React, Vitest + Testing Library, MSW, Playwright |

## Stack khuyến nghị

| Nhu cầu | Thư viện |
|---|---|
| Build | Vite |
| Routing | React Router hoặc TanStack Router |
| Server state | TanStack Query |
| Client state | Zustand (chỉ khi thật cần) |
| Form | React Hook Form + Zod |
| Styling | Tailwind CSS (+ shadcn/ui) hoặc CSS Modules |
| Test | Vitest + Testing Library + MSW; Playwright cho E2E |

## Checklist nhanh

- [ ] Function component + hooks; không class component
- [ ] Mỗi component một file, tên `PascalCase`, **named export**, ≤ 150 dòng (tối đa 250)
- [ ] UI lặp ở nơi thứ 2 → tách component; dùng ở ≥ 2 feature → đưa vào `src/components/`
- [ ] Không hardcode route, text, màu, số: dùng `ROUTES`, i18n, design token, constants
- [ ] Props có type rõ ràng; không truyền quá nhiều prop (> ~7 là dấu hiệu cần tách)
- [ ] Dữ liệu server dùng TanStack Query, không `useEffect` + `fetch` thủ công
- [ ] Không lưu state có thể **tính ra** từ props/state khác
- [ ] `key` ổn định cho list (id, không dùng index nếu list thay đổi)
- [ ] Logic phức tạp tách thành custom hook `useXxx`
- [ ] Mỗi màn hình có đủ loading / error / empty
- [ ] Không race condition: query key đủ tham số, abort request cũ, debounce ô tìm kiếm, disable nút khi đang gửi
- [ ] Không giá trị Tailwind tuỳ ý (`w-[37px]`); màu, khoảng cách lấy từ token
- [ ] Feature không import lẫn nhau (ESLint ép)

## Nguồn tham khảo

- [alan2207/bulletproof-react](https://github.com/alan2207/bulletproof-react)
- [react.dev](https://react.dev/learn), đặc biệt [You Might Not Need an Effect](https://react.dev/learn/you-might-not-need-an-effect)
- [TanStack Query docs](https://tanstack.com/query/latest)
