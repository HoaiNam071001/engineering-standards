# Repo tham khảo bên ngoài: theo loại dự án

Danh sách repo **chuyên biệt** để học thêm quy chuẩn khi bộ chuẩn này chưa có stack tương ứng, hoặc cần đào sâu hơn.
Muốn đưa quy tắc từ một repo vào bộ chuẩn, dùng skill [learn-from-repo](../skills/learn-from-repo/SKILL.md).

> Repo bên ngoài thay đổi theo thời gian. Kiểm tra repo còn được duy trì (commit gần đây, issue được trả lời) trước khi học theo.
> Đánh dấu: ⭐ = nên đọc trước · 🤖 = có sẵn skill/rule cho AI agent

## 1. Chuẩn chung & code review

| Repo | Học được gì |
|---|---|
| ⭐ [google/eng-practices](https://github.com/google/eng-practices) | Quy trình code review |
| [google/styleguide](https://github.com/google/styleguide) | Style guide nhiều ngôn ngữ |
| ⭐ [ryanmcdermott/clean-code-javascript](https://github.com/ryanmcdermott/clean-code-javascript) | Clean Code áp dụng cho JS |
| [labs42io/clean-code-typescript](https://github.com/labs42io/clean-code-typescript) | Clean Code cho TS |
| [airbnb/javascript](https://github.com/airbnb/javascript) | Style JS/React chi tiết |
| [joelparkerhenderson/architecture-decision-record](https://github.com/joelparkerhenderson/architecture-decision-record) | Mẫu ADR |

## 2. Frontend web

| Loại dự án | Repo | Học được gì |
|---|---|---|
| React SPA | ⭐ [alan2207/bulletproof-react](https://github.com/alan2207/bulletproof-react) | Cấu trúc feature-based, API layer, test |
| React / Next.js | ⭐🤖 [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Skill `vercel-react-best-practices`: quy tắc hiệu năng React/Next (waterfall, bundle, re-render), composition patterns |
| Frontend kiến trúc | [feature-sliced/documentation](https://github.com/feature-sliced/documentation) | Feature-Sliced Design: phân tầng và luật import |
| Component library | [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | Cách thiết kế component dùng chung, variant, a11y |
| Next.js full-stack | [t3-oss/create-t3-app](https://github.com/t3-oss/create-t3-app) | Next.js + tRPC + Prisma + env validate |
| Next.js enterprise | ⭐🤖 [Blazity/next-enterprise](https://github.com/Blazity/next-enterprise) | Lint có message hướng dẫn sửa, một action client cho Server Action, cache tag tập trung, `AGENTS.md` mẫu |
| React (agency) | [infinum/JS-React-Example](https://github.com/infinum/JS-React-Example) | Cấu trúc và quy ước của một agency lâu năm |
| Kiến trúc FE | [stevekinney/frontend-architecture-topics](https://github.com/stevekinney/frontend-architecture-topics) | Danh sách chủ đề kiến trúc FE: state, persistent state, browserslist, microfrontend |
| Vue / Nuxt | [Vue Style Guide](https://vuejs.org/style-guide/), [nuxt/nuxt](https://github.com/nuxt/nuxt) | Quy tắc component Vue, cấu trúc Nuxt |

## 3. Backend Node.js

| Loại dự án | Repo | Học được gì |
|---|---|---|
| Node.js chung | ⭐ [goldbergyoni/nodebestpractices](https://github.com/goldbergyoni/nodebestpractices) | 100+ best practice: cấu trúc, lỗi, bảo mật, production |
| Test JS | [goldbergyoni/javascript-testing-best-practices](https://github.com/goldbergyoni/javascript-testing-best-practices) | Cách viết test JS/Node: tên test 3 phần, property-based, mutation |
| Test backend | ⭐ [goldbergyoni/nodejs-testing-best-practices](https://github.com/goldbergyoni/nodejs-testing-best-practices) | 5 đầu ra của test BE, chặn mạng, DB thật, test message queue |
| Backend tổng quát | [Sairyss/backend-best-practices](https://github.com/Sairyss/backend-best-practices) | Validate rẻ → đắt, backup, quyền DB tối thiểu, log ra stdout |
| DDD / Hexagonal | ⭐ [Sairyss/domain-driven-hexagon](https://github.com/Sairyss/domain-driven-hexagon) | Kiến trúc nghiệp vụ phức tạp |
| NestJS | [brocoders/nestjs-boilerplate](https://github.com/brocoders/nestjs-boilerplate) | Boilerplate NestJS đầy đủ (auth, i18n, file) |
| API design | [microsoft/api-guidelines](https://github.com/microsoft/api-guidelines) | Quy ước REST API |

## 3b. Backend Go

| Loại dự án | Repo | Học được gì |
|---|---|---|
| Style guide | ⭐ [Google Go Style Guide](https://google.github.io/styleguide/go/) | Đặt tên, lỗi, test (nguồn chính khi bộ chuẩn chưa nói tới) |
| Style guide | ⭐ [uber-go/guide](https://github.com/uber-go/guide) | Lỗi, goroutine, channel, enum, functional options. ⚠️ Một số mục đã cũ (`go.uber.org/atomic`) |
| DDD / CQRS | ⭐ [ThreeDotsLabs/wild-workouts-go-ddd-example](https://github.com/ThreeDotsLabs/wild-workouts-go-ddd-example) | Command/query mỗi file, decorator, contract test cho repository |
| Clean architecture | [evrone/go-clean-template](https://github.com/evrone/go-clean-template) | Bố cục `internal/`, interface ở `contracts.go`, Makefile, `AGENTS.md` mẫu. ⚠️ Bộ linter quá chặt, nên bắt đầu nhỏ hơn |

## 4. Mobile

| Loại dự án | Repo | Học được gì |
|---|---|---|
| React Native / Expo | ⭐ [obytes/react-native-template-obytes](https://github.com/obytes/react-native-template-obytes) | Expo Router, TS, NativeWind, React Query, EAS, CI |
| React Native | [infinitered/ignite](https://github.com/infinitered/ignite) | Boilerplate + generator, cấu trúc lâu năm |
| React Native | 🤖 [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Skill React Native |

## 5. Loại dự án khác

| Loại dự án | Repo |
|---|---|
| Monorepo | [vercel/turborepo](https://github.com/vercel/turborepo) (thư mục `examples/`) |
| Browser extension | [wxt-dev/wxt](https://github.com/wxt-dev/wxt) |
| Desktop (Electron) | [electron-vite](https://github.com/alex8088/electron-vite) |
| System design | [donnemartin/system-design-primer](https://github.com/donnemartin/system-design-primer) |

## 6. Skill & quy trình cho AI agent 🤖

| Repo | Học được gì |
|---|---|
| ⭐ [anthropics/skills](https://github.com/anthropics/skills) | Skill chính thức của Anthropic, có `skill-creator` để viết skill mới đúng chuẩn |
| ⭐ [obra/superpowers](https://github.com/obra/superpowers) | Skill quy trình: `systematic-debugging` (tìm nguyên nhân gốc trước khi sửa), `test-driven-development`, `verification-before-completion` |
| [wshobson/agents](https://github.com/wshobson/agents) | Bộ lớn agent/skill theo lĩnh vực, tối ưu cài từng phần để tiết kiệm token |
| [travisvn/awesome-claude-skills](https://github.com/travisvn/awesome-claude-skills) | Danh sách skill được chọn lọc |
| [rohitg00/awesome-claude-code-toolkit](https://github.com/rohitg00/awesome-claude-code-toolkit) | Tổng hợp agent, skill, hook, rule |

> ⚠️ Skill bên ngoài có thể chạy lệnh và đọc file. **Đọc SKILL.md và script đi kèm trước khi cài**, ưu tiên repo chính thức hoặc được dùng rộng rãi.

## 7. Repo nội bộ

| Repo | Học được gì |
|---|---|
| [HoaiNam071001/knowledge-lab](https://github.com/HoaiNam071001/knowledge-lab) | Auto-discovery module bằng `import.meta.glob` (thêm module = thêm folder), lazy load theo folder, prerender trang chủ (SSG) và render tất định, `CLAUDE.md` có "quy tắc quan trọng nhất" + "non-goals", bộ skill theo vòng đời (`/new-widget` → `/update-widget` → `/complete-widget`) |
