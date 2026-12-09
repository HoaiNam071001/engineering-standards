# Engineering Standards

Bộ tiêu chuẩn code và kiến trúc dùng chung cho mọi dự án, tập trung vào hệ sinh thái **JavaScript / TypeScript**.
Mục tiêu: dự án mới khởi động nhanh, code nhất quán, review dễ, và bộ chuẩn tự lớn dần theo thời gian.

## Cấu trúc

```
engineering-standards/
├── core/                  # Nguyên tắc chung, áp dụng cho MỌI stack
│   ├── RULES.md           # Luật cứng (tiếng Anh, ngắn): được nhúng vào AGENTS.md của dự án
│   ├── principles.md      # Clean Code, SOLID, KISS, YAGNI
│   ├── naming.md          # Quy tắc đặt tên
│   ├── code-organization.md # Giới hạn dòng, chia nhỏ, tách dùng chung, constants
│   ├── error-handling.md  # Xử lý lỗi & logging
│   ├── debugging.md       # Quy trình debug + debug cùng AI tiết kiệm token
│   ├── testing.md         # Chiến lược test, factory, snapshot
│   ├── security.md        # Bảo mật cơ bản
│   ├── code-review.md     # Quy trình & checklist review
│   ├── git.md             # Branch, commit, PR
│   ├── i18n.md            # Đa ngôn ngữ, key, format theo locale
│   ├── datetime-money.md  # Ngày giờ (UTC) & tiền (không float)
│   ├── performance.md     # Performance budget, đo lường
│   ├── accessibility.md   # WCAG AA, bàn phím, tương phản
│   ├── dependencies.md    # Chọn, cập nhật, gỡ thư viện
│   ├── feature-flags.md   # Loại flag, đặt tên, dọn flag
│   ├── documentation.md   # Comment, JSDoc, TODO, deprecation
│   └── ai-assisted-coding.md # Quy tắc khi code cùng AI
├── architecture/          # Kiến trúc dùng chung FE / BE / hệ thống
│   ├── system-overview.md # Bức tranh tổng thể, chọn mô hình theo quy mô
│   ├── frontend.md        # Feature-based, state, gọi API
│   ├── backend.md         # Layered → Clean/Hexagonal, modular monolith
│   ├── api-design.md      # Chuẩn REST API, định dạng lỗi, phân trang
│   ├── database.md        # Đặt tên, kiểu dữ liệu, index, migration an toàn
│   ├── caching.md         # Các tầng cache, key, invalidation
│   ├── monorepo.md        # Chia sẻ type/schema giữa FE và BE
│   └── adr/               # Architecture Decision Records
├── stacks/                # Chuẩn RIÊNG cho từng stack, mỗi stack 1 folder (có RULES.md = bản luật cứng)
│   ├── _template/         # Khuôn để tạo stack mới
│   ├── javascript/
│   ├── typescript/
│   ├── react/             # + components, async-data, forms, styling
│   ├── nextjs/
│   ├── nodejs/
│   └── go/
├── process/               # Quy trình: DoD, CI/CD, release, CODEOWNERS, tech debt, onboarding, incident
├── ai/                    # Tiêu chuẩn làm việc với AI: codebase sẵn sàng cho AI, CLAUDE.md/AGENTS.md,
│                          #   skill & subagent, hook & quyền, MCP, quy trình giao việc
├── skills/                # Skill cho Claude / AI agent (xem skills/README.md)
│   ├── engineering-standards/ # Áp dụng bộ chuẩn khi code / review / debug
│   └── learn-from-repo/       # Học quy chuẩn từ repo bên ngoài
├── references/
│   └── external-repos.md  # Repo chuyên biệt theo loại dự án (web, BE, mobile, AI skill...)
├── templates/
│   ├── CLAUDE.template.md # Mẫu CLAUDE.md cho từng dự án (copy và đổi tên thành CLAUDE.md)
│   ├── project-skill/     # Mẫu SKILL.md cho skill riêng của dự án
│   ├── claude-setup/      # Bộ .claude/ mẫu: settings, hook, subagent, rule (cài bằng scripts/setup-ai.sh)
│   └── tooling/           # ESLint, Prettier, tsconfig, commitlint, husky mẫu (setup-ai.sh --tooling)
└── scripts/
    ├── new-stack.sh       # Tạo folder stack mới từ template
    ├── setup-ai.sh        # Cài cấu hình AI + luật cứng + tooling vào một dự án
    ├── install-skills.sh  # Cài skill vào ~/.claude/skills (điền sẵn đường dẫn repo này)
    └── check-links.mjs    # Kiểm tra link nội bộ (chạy trong CI)
```

## Cách dùng

1. **Đọc `core/` trước**: đây là luật chung, stack nào cũng phải theo.
2. **Đọc folder stack** của dự án (ví dụ `stacks/react/` + `stacks/typescript/`).
   Một dự án có thể dùng nhiều stack cùng lúc.
3. **Copy cấu hình tool** từ `stacks/<stack>/tooling.md` vào dự án.
4. **Thiết lập AI cho dự án**: `./scripts/setup-ai.sh <dự-án> --stack react,nextjs --tooling` (nhúng "luật cứng" vào `AGENTS.md`, copy ESLint/Prettier/tsconfig), rồi đọc [ai/README.md](ai/README.md).
   Cài skill dùng chung cho mọi dự án trên máy: `./scripts/install-skills.sh`.
5. **Ghi lại quyết định kiến trúc quan trọng** bằng ADR trong dự án (mẫu tại `architecture/adr/`).

### Thứ tự ưu tiên khi có mâu thuẫn

Quyết định có chủ đích của dự án (ví dụ có ADR) > `stacks/<stack>/` > `core/` > thói quen cá nhân.
Stack được phép ghi đè `core/`, và dự án được phép ghi đè stack, nhưng phải nói rõ lý do.

## Thêm stack mới

```bash
./scripts/new-stack.sh vue
```

Lệnh trên tạo `stacks/vue/` từ `stacks/_template/` và thêm stack vào bảng bên dưới. Xem chi tiết trong [CONTRIBUTING.md](CONTRIBUTING.md).

## Danh sách stack

| Stack | Mô tả | Dựa trên |
|---|---|---|
| [javascript](stacks/javascript/) | JS thuần (ES2022+), nền cho mọi stack JS | airbnb/javascript, clean-code-javascript |
| [typescript](stacks/typescript/) | Quy tắc TS, dùng kèm mọi stack JS | Google TS Style Guide, typescript-eslint |
| [react](stacks/react/) | React SPA (Vite) | alan2207/bulletproof-react |
| [nextjs](stacks/nextjs/) | Next.js App Router | Next.js docs, bulletproof-react |
| [nodejs](stacks/nodejs/) | Backend Node.js (Express / NestJS) | goldbergyoni/nodebestpractices, domain-driven-hexagon |
| [go](stacks/go/) | Backend service, CLI, worker viết bằng Go | Google Go Style Guide, uber-go/guide, wild-workouts, go-clean-template |

<!-- STACK-LIST-END -->

## Nguồn tham khảo gốc

- [google/eng-practices](https://github.com/google/eng-practices): code review
- [google/styleguide](https://github.com/google/styleguide): style guide nhiều ngôn ngữ
- [ryanmcdermott/clean-code-javascript](https://github.com/ryanmcdermott/clean-code-javascript)
- [airbnb/javascript](https://github.com/airbnb/javascript)
- [goldbergyoni/nodebestpractices](https://github.com/goldbergyoni/nodebestpractices)
- [alan2207/bulletproof-react](https://github.com/alan2207/bulletproof-react)
- [Sairyss/domain-driven-hexagon](https://github.com/Sairyss/domain-driven-hexagon)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [joelparkerhenderson/architecture-decision-record](https://github.com/joelparkerhenderson/architecture-decision-record)
