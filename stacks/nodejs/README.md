# nodejs

> Phạm vi: Backend Node.js + TypeScript: REST API, worker. **NestJS** khuyến nghị cho dự án vừa/lớn; **Express/Fastify** cho service nhỏ.

**Dùng kèm**: [core/](../../core/) · [javascript](../javascript/) · [typescript](../typescript/) · [architecture/backend.md](../../architecture/backend.md) · [architecture/api-design.md](../../architecture/api-design.md)

| File | Nội dung |
|---|---|
| [coding-style.md](coding-style.md) | Controller/service/repository, validate, lỗi, config, async, DB, bảo mật |
| [project-structure.md](project-structure.md) | Cấu trúc NestJS và Express theo module |
| [tooling.md](tooling.md) | tsconfig BE, ORM, test với Testcontainers, Docker, CI |

## Stack khuyến nghị

| Nhu cầu | Thư viện |
|---|---|
| Framework | **NestJS** (vừa/lớn) · Fastify / Express (nhỏ) |
| Validate | Zod (`nestjs-zod`) hoặc class-validator |
| ORM / query | Prisma hoặc Drizzle |
| Database | PostgreSQL |
| Cache / queue | Redis + BullMQ |
| Logging | pino (`nestjs-pino`) |
| Auth | JWT/session + Passport (NestJS) hoặc Better Auth |
| API docs | OpenAPI (`@nestjs/swagger`) |
| Test | Vitest/Jest + Supertest + Testcontainers |

## Checklist nhanh

- [ ] Chia theo **module nghiệp vụ**; controller mỏng, logic trong service
- [ ] Validate mọi input ở biên (body, query, params, header, env)
- [ ] Error handler tập trung, định dạng lỗi chuẩn theo [api-design.md](../../architecture/api-design.md#định-dạng-lỗi)
- [ ] Config đọc & validate một lần khi khởi động; không `process.env` rải rác
- [ ] Structured logging với `requestId`; không `console.log`
- [ ] Không chặn event loop (CPU nặng → worker thread / queue)
- [ ] Transaction cho thao tác ghi nhiều bảng
- [ ] Graceful shutdown (đóng HTTP server, DB, queue khi nhận SIGTERM)
- [ ] Health check `/health` và `/health/ready`
- [ ] Integration test với DB thật (Testcontainers)

## Nguồn tham khảo

- [goldbergyoni/nodebestpractices](https://github.com/goldbergyoni/nodebestpractices)
- [Sairyss/domain-driven-hexagon](https://github.com/Sairyss/domain-driven-hexagon)
- [NestJS docs](https://docs.nestjs.com/)
- [brocoders/nestjs-boilerplate](https://github.com/brocoders/nestjs-boilerplate)
