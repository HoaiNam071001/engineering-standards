# nextjs

> Phạm vi: ứng dụng Next.js dùng **App Router**. Phù hợp cho website cần SEO, dashboard, hoặc full-stack nhỏ/vừa.

**Dùng kèm**: [core/](../../core/) · [javascript](../javascript/) · [typescript](../typescript/) · [react](../react/) · [architecture/frontend.md](../../architecture/frontend.md)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Server vs Client Component, data fetching, Server Actions, cache, bảo mật |
| [project-structure.md](project-structure.md) | `app/` chỉ để routing, logic nằm trong `features/` |
| [tooling.md](tooling.md) | ESLint Next, env, Vitest, Playwright |

## Checklist nhanh

- [ ] **Server Component mặc định**; chỉ thêm `'use client'` khi cần state, effect, event handler, browser API
- [ ] `'use client'` đặt ở component **lá** càng thấp càng tốt
- [ ] Fetch dữ liệu ở Server Component; không fetch API nội bộ của chính mình qua HTTP từ server
- [ ] Server Action / Route Handler: **validate input bằng Zod + kiểm tra quyền** như một API public
- [ ] Code chỉ chạy server import `server-only`; secret không có tiền tố `NEXT_PUBLIC_`
- [ ] Mỗi route có `loading.tsx` / `error.tsx` khi cần; `not-found.tsx` cho 404
- [ ] `app/` chỉ chứa routing & ghép trang; logic nghiệp vụ ở `features/`
- [ ] Dùng `next/image`, `next/font`, `next/link`
- [ ] `metadata` / `generateMetadata` cho SEO

## Nguồn tham khảo

- [Next.js docs](https://nextjs.org/docs), đặc biệt [Data Security](https://nextjs.org/docs/app/guides/data-security)
- [alan2207/bulletproof-react](https://github.com/alan2207/bulletproof-react) (có ví dụ Next.js App Router)
