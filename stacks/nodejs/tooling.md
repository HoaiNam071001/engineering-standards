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
  const container = await new PostgreSqlContainer('postgres:17-alpine').start();
  process.env.DATABASE_URL = container.getConnectionUri();
  execSync('pnpm prisma migrate deploy', { env: process.env });
  return container;
}
```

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
