# nodejs: Tooling

Mở rộng từ [javascript/tooling.md](../javascript/tooling.md) và [typescript/tooling.md](../typescript/tooling.md).

## Khởi tạo NestJS

```bash
pnpm dlx @nestjs/cli new my-api --package-manager pnpm --strict
pnpm add @nestjs/config nestjs-pino pino-http helmet @nestjs/throttler @nestjs/swagger @nestjs/terminus zod nestjs-zod
pnpm add @prisma/client && pnpm add -D prisma
pnpm add -D @testcontainers/postgresql supertest @types/supertest
```

## `tsconfig.json` (NestJS)

```json
{
  "extends": "./tsconfig.base.json",
  "compilerOptions": {
    "module": "CommonJS",
    "moduleResolution": "Node10",
    "target": "ES2022",
    "outDir": "./dist",
    "experimentalDecorators": true,
    "emitDecoratorMetadata": true,
    "verbatimModuleSyntax": false,
    "sourceMap": true,
    "incremental": true
  }
}
```

> `tsconfig.base.json` là cấu hình strict ở [typescript/tooling.md](../typescript/tooling.md). NestJS hiện vẫn chạy tốt nhất với CommonJS; Express/Fastify thuần có thể dùng ESM (`"module": "NodeNext"`).

ESLint: tắt rule xung đột với decorator/DI của NestJS nếu cần:
```js
{
  files: ['src/**/*.ts'],
  rules: {
    '@typescript-eslint/consistent-type-imports': 'off', // DI cần import giá trị, không phải type
    '@typescript-eslint/no-extraneous-class': ['error', { allowWithDecorator: true }],
  },
}
```

## Database: Prisma

```json
{
  "scripts": {
    "db:migrate": "prisma migrate dev",
    "db:deploy": "prisma migrate deploy",
    "db:generate": "prisma generate",
    "db:seed": "tsx prisma/seed.ts",
    "db:studio": "prisma studio"
  }
}
```

- `migrate dev` chỉ dùng ở local; CI/CD dùng `migrate deploy`.
- Đặt tên model `PascalCase` số ít, map sang bảng `snake_case` số nhiều (`@@map("order_items")`), cột `@map("created_at")`.

## Test

- **Unit** (service, domain): Vitest/Jest, mock repository bằng fake in-memory.
- **Integration/E2E** (API + DB thật): Supertest + **Testcontainers** PostgreSQL.

```ts
// test/setup-db.ts
import { PostgreSqlContainer } from '@testcontainers/postgresql';
import { execSync } from 'node:child_process';

export async function startTestDb() {
  const container = await new PostgreSqlContainer('postgres:17-alpine')
    // DB test không cần an toàn khi mất điện → tắt ghi đĩa đồng bộ, chạy nhanh hơn nhiều
    .withCommand(['postgres', '-c', 'fsync=off', '-c', 'synchronous_commit=off', '-c', 'full_page_writes=off'])
    .withTmpFs({ '/var/lib/postgresql/data': 'rw' })   // dữ liệu nằm trong RAM (đường dẫn khác với image postgres 18+)
    .start();
  process.env.DATABASE_URL = container.getConnectionUri();
  execSync('pnpm prisma migrate deploy', { env: process.env });
  return container;
}
```

- **Dùng đúng loại DB như production.** Không thay PostgreSQL bằng SQLite hay DB in-memory (pg-mem) khi test: khác biệt về kiểu dữ liệu, ràng buộc, transaction, JSON, lock sẽ để lọt bug. Muốn nhanh thì chỉnh DB thật như trên, khởi động container **một lần** cho cả lượt chạy (Vitest `globalSetup`), không phải mỗi file.
- **Server test chạy trong cùng process với test, trên port ngẫu nhiên** (port `0`, hệ điều hành tự cấp), để chạy song song nhiều worker không đụng port và debug được bằng breakpoint:
  ```ts
  // NestJS
  const app = moduleRef.createNestApplication();
  await app.init();
  const res = await request(app.getHttpServer()).get('/orders');   // supertest tự dùng port ngẫu nhiên

  // Cần URL thật (ví dụ cho client HTTP khác):
  await app.listen(0);
  const baseUrl = await app.getUrl();
  ```
- **Chặn mọi request mạng ra ngoài** khi chạy test: test không được phụ thuộc internet hay dịch vụ thật; request nào chưa được mock phải làm test **lỗi ngay**, không âm thầm gọi ra ngoài.
  ```ts
  // test/setup.ts (setupFiles)
  import { setupServer } from 'msw/node';

  export const mswServer = setupServer();
  beforeAll(() => mswServer.listen({
    onUnhandledRequest(req, print) {
      const { hostname } = new URL(req.url);
      if (hostname === '127.0.0.1' || hostname === 'localhost') return;   // server test của chính mình
      print.error();                                                       // còn lại: lỗi
    },
  }));
  afterEach(() => mswServer.resetHandlers());
  afterAll(() => mswServer.close());
  ```
  Dùng nock thì tương đương: `nock.disableNetConnect(); nock.enableNetConnect('127.0.0.1');`. Các công cụ này chỉ chặn HTTP; kết nối DB/Redis (TCP) không bị ảnh hưởng. Khởi động Testcontainers trong `globalSetup` (chạy trước, tách khỏi phần chặn mạng).
- Nguyên tắc chung về dữ liệu test, 5 đầu ra cần kiểm tra, test message queue: xem [core/testing.md](../../core/testing.md#test-backend-kiểm-tra-đủ-5-đầu-ra).

## Local dev: `docker-compose.yml`

```yaml
services:
  postgres:
    image: postgres:17-alpine
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: app
      POSTGRES_DB: app
    ports: ['5432:5432']
    volumes: [pgdata:/var/lib/postgresql/data]
  redis:
    image: redis:7-alpine
    ports: ['6379:6379']
volumes:
  pgdata:
```

## `Dockerfile` (multi-stage, non-root)

```dockerfile
FROM node:22-alpine AS base
RUN corepack enable
WORKDIR /app

FROM base AS deps
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

FROM deps AS build
COPY . .
RUN pnpm prisma generate && pnpm build && pnpm prune --prod

FROM node:22-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --from=build --chown=node:node /app/prisma ./prisma
COPY --from=build --chown=node:node /app/package.json ./
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]
```

## CI: thêm vào workflow chung

```yaml
      - run: pnpm prisma generate
      - run: pnpm test            # unit
      - run: pnpm test:e2e        # Testcontainers cần Docker, có sẵn trên ubuntu-latest
```
