# javascript

> Phạm vi: JavaScript hiện đại (ES2022+). Đây là **nền** cho mọi stack JS/TS khác; dự án TS vẫn phải theo các quy tắc ở đây.

**Dùng kèm**: [core/](../../core/)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Quy tắc viết JS |
| [project-structure.md](project-structure.md) | Cấu trúc chung cho package/thư viện JS |
| [tooling.md](tooling.md) | ESLint, Prettier, Husky, lint-staged, commitlint, CI. **Cấu hình nền cho mọi stack JS** |

## Checklist nhanh

- [ ] `const` mặc định, `let` khi cần gán lại, **không dùng `var`**
- [ ] So sánh bằng `===` / `!==`
- [ ] `async/await` thay vì chuỗi `.then()`; không để Promise trôi nổi (luôn `await` hoặc xử lý)
- [ ] ES Modules (`import`/`export`), **named export** ưu tiên hơn default export
- [ ] Không mutate tham số đầu vào; dùng spread / `structuredClone`
- [ ] Optional chaining `?.` và nullish coalescing `??` thay cho `&&` / `||` khi xử lý null
- [ ] Không `console.log` trong code commit (dùng logger)
- [ ] Prettier + ESLint chạy ở pre-commit và CI

## Nguồn tham khảo

- [airbnb/javascript](https://github.com/airbnb/javascript)
- [ryanmcdermott/clean-code-javascript](https://github.com/ryanmcdermott/clean-code-javascript)
- [Google JavaScript Style Guide](https://google.github.io/styleguide/jsguide.html)
