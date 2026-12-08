# typescript

> Phạm vi: mọi dự án TypeScript: FE, BE, thư viện. Dùng kèm với stack framework (react, nextjs, nodejs).

**Dùng kèm**: [core/](../../core/) · [javascript](../javascript/)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Quy tắc viết TS: type, interface, generic, enum, narrowing |
| [project-structure.md](project-structure.md) | Tổ chức type, path alias, cấu hình tsconfig |
| [tooling.md](tooling.md) | `tsconfig` chuẩn, typescript-eslint |

## Checklist nhanh

- [ ] `strict: true` + `noUncheckedIndexedAccess` trong tsconfig
- [ ] **Không dùng `any`**: dùng `unknown` rồi thu hẹp kiểu (narrowing)
- [ ] Không dùng `as` để "ép" kiểu khi chưa kiểm tra; không dùng non-null `!` tuỳ tiện
- [ ] Dữ liệu từ bên ngoài (API, form, env) → validate bằng **Zod**, suy ra type bằng `z.infer`
- [ ] Union literal (`'PAID' | 'SHIPPED'`) hoặc `as const` thay vì `enum`
- [ ] Kiểu trả về tường minh cho hàm public / exported
- [ ] `import type` cho import chỉ dùng làm type
- [ ] Không tiền tố `I` cho interface, không hậu tố `Type` thừa

## Nguồn tham khảo

- [Google TypeScript Style Guide](https://google.github.io/styleguide/tsguide.html)
- [typescript-eslint](https://typescript-eslint.io/)
- [Total TypeScript](https://www.totaltypescript.com/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
