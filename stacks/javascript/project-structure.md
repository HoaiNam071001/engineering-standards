# javascript: Cấu trúc dự án

Cấu trúc chung cho một package/thư viện hoặc tool JS/TS. Ứng dụng cụ thể xem [react](../react/project-structure.md), [nextjs](../nextjs/project-structure.md), [nodejs](../nodejs/project-structure.md).

```
my-package/
├── src/
│   ├── index.ts           # public API: chỉ export những gì người dùng cần
│   ├── <module>/
│   │   ├── <module>.ts
│   │   └── <module>.test.ts
│   └── utils/
├── tests/                 # test tích hợp / e2e (unit test để cạnh code)
├── scripts/               # script hỗ trợ dev/build
├── docs/
│   └── adr/
├── .github/
│   ├── workflows/ci.yml
│   └── pull_request_template.md
├── .editorconfig
├── .env.example           # liệt kê mọi biến môi trường, KHÔNG có giá trị thật
├── .gitignore
├── .nvmrc                 # cố định phiên bản Node
├── eslint.config.js
├── .prettierrc
├── package.json
├── README.md
└── CHANGELOG.md           # (thư viện) sinh tự động từ commit
```

## Quy tắc

- Tên file / folder: `kebab-case` (`format-price.ts`). Ngoại lệ do framework (React component có thể `PascalCase` nếu team chọn, **nhưng thống nhất**).
- Unit test đặt **cạnh file nguồn**: `format-price.ts` ↔ `format-price.test.ts`.
- Mỗi folder module có `index.ts` làm public API khi module đó được dùng từ bên ngoài.
- Không tạo folder "rác" kiểu `helpers/`, `misc/`, `common/` chứa mọi thứ. Đặt tên theo chức năng (`date/`, `currency/`).
- `README.md` của dự án tối thiểu có: mô tả, yêu cầu (Node version), cách chạy local, biến môi trường, cách test, cách deploy.

## `package.json` scripts chuẩn

Đặt tên script thống nhất giữa mọi dự án để ai cũng chạy được ngay:

```json
{
  "scripts": {
    "dev": "...",
    "build": "...",
    "start": "...",
    "lint": "eslint .",
    "lint:fix": "eslint . --fix",
    "format": "prettier --write .",
    "format:check": "prettier --check .",
    "typecheck": "tsc --noEmit",
    "test": "vitest run",
    "test:watch": "vitest",
    "test:coverage": "vitest run --coverage",
    "verify": "pnpm format:check && pnpm lint && pnpm typecheck && pnpm test",
    "verify:quick": "pnpm lint && pnpm typecheck",
    "prepare": "husky"
  }
}
```

`verify` là **một lệnh kiểm tra tất cả**: người, AI (hook Stop) và CI cùng dùng. Xem [ai/codebase-readiness.md](../../ai/codebase-readiness.md#3-tự-chạy-được-self-serve).
