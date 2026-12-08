# Codebase sẵn sàng cho AI

AI **khuếch đại** những gì codebase đang có: pattern tốt được nhân bản, pattern xấu cũng vậy. Một codebase "sẵn sàng cho AI" cũng chính là codebase dễ làm việc cho người.

## 1. Năm trụ cột

| # | Trụ cột | Vì sao quan trọng với AI | Đã có trong bộ chuẩn |
|---|---|---|---|
| 1 | **Vòng phản hồi nhanh** (type, test, lint) | AI biết mình sai ngay và tự sửa, không cần người chỉ | [typescript](../stacks/typescript/), [testing](../core/testing.md), [tooling](../stacks/javascript/tooling.md) |
| 2 | **Nhất quán** | Một cách làm cho mỗi việc → AI không phải đoán chọn kiểu nào | [naming](../core/naming.md), [code-organization](../core/code-organization.md), stack guides |
| 3 | **Dễ định vị** | File nhỏ, tên rõ, cấu trúc theo feature → tìm đúng chỗ, đọc ít token | [code-organization](../core/code-organization.md), [frontend](../architecture/frontend.md), [backend](../architecture/backend.md) |
| 4 | **Có mẫu để bắt chước** | AI copy pattern giỏi hơn đọc quy tắc | **Mới** (mục 2) |
| 5 | **Tự chạy được** | AI chạy app/test local không cần người hỗ trợ | **Mới** (mục 3) |

## 2. Mẫu chuẩn (golden examples)

Quy tắc viết bằng chữ dễ bị hiểu sai; một file mẫu đúng chuẩn thì không.

- Mỗi **loại** đơn vị code có **một mẫu chuẩn** được chỉ định rõ:

  | Loại | Mẫu |
  |---|---|
  | Feature FE | `src/features/orders/` (đủ api, components, hooks, test) |
  | Module BE | `src/modules/orders/` (controller, service, repository, DTO, test) |
  | Component dùng chung | `src/components/ui/button.tsx` + test |
  | Test tích hợp API | `orders.controller.e2e.test.ts` |
  | Migration | Một migration expand/contract mẫu |

- Ghi bảng này vào `CLAUDE.md` ("làm giống X"), và giữ mẫu **luôn đúng chuẩn mới nhất**: đổi chuẩn thì sửa mẫu trước.
- Có `_template/` cho thứ được tạo đi tạo lại; kèm skill `/new-<x>` dùng template đó.

## 3. Tự chạy được (self-serve)

| Yêu cầu | Cách làm |
|---|---|
| **Một lệnh kiểm tra tất cả** | `pnpm verify` = format:check + lint + typecheck + test. AI (và hook Stop) chỉ cần nhớ một lệnh |
| **Test chạy hẹp được** | `pnpm vitest run <path>` chạy dưới vài giây cho một file |
| **Chạy local không cần dịch vụ thật** | `docker compose up` cho DB/Redis; dịch vụ bên ngoài mock bằng MSW / fake adapter |
| **Dữ liệu mẫu** | `pnpm db:seed` idempotent; factory cho test ([testing.md](../core/testing.md#dữ-liệu-test-dùng-factory)) |
| **Không cần secret thật để chạy dev** | `.env.example` có giá trị dev chạy được ngay |
| **Lỗi lint tự giải thích** | Rule chặn pattern luôn có `message` nói dùng gì thay thế và xem tài liệu nào ([tooling](../stacks/javascript/tooling.md#thông-báo-lint-phải-nói-cách-sửa)). AI đọc output lint là tự sửa đúng, không đoán |
| **Không lách được rule** | `reportUnusedDisableDirectives` + bắt buộc lý do cho `eslint-disable`; quy định trong `CLAUDE.md`: sửa code, không tắt rule |
| **Lỗi rõ ràng** | Config validate lúc khởi động, báo đúng biến thiếu; lỗi có `code` + message nói cách sửa |
| **Test tất định** | Không phụ thuộc giờ thật, mạng, thứ tự chạy; không flaky |

```json
{
  "scripts": {
    "verify": "pnpm format:check && pnpm lint && pnpm typecheck && pnpm test",
    "verify:quick": "pnpm lint && pnpm typecheck"
  }
}
```

## 4. Những điều cần lưu ý thêm

| Lưu ý | Vì sao | Cách làm |
|---|---|---|
| **Code cũ lệch chuẩn** | AI thấy 2–3 cách làm, chọn ngẫu nhiên, thường chọn cách cũ vì nhiều hơn | Đánh dấu thư mục legacy trong CLAUDE.md ("không bắt chước `src/legacy/`"); chuyển dần; dùng rule `paths` cho vùng legacy |
| **"Phép thuật" ngầm** | Metaprogramming, decorator tự đăng ký, biến global, monkey patch khiến AI không lần theo được luồng | Ưu tiên import tường minh; cơ chế ngầm (auto-discovery) phải được mô tả trong CLAUDE.md kèm sơ đồ |
| **File sinh tự động** | AI sửa file generated → bị ghi đè, hoặc tốn token đọc | Để trong thư mục riêng (`src/generated/`), header "DO NOT EDIT", chặn sửa bằng hook, loại khỏi việc đọc |
| **Type lỏng ở ranh giới** | `any` ở API/DB → AI đoán cấu trúc dữ liệu | Zod ở biên, type generate từ OpenAPI/Prisma |
| **Tài liệu xa code** | Wiki ngoài repo AI không đọc được, thường lỗi thời | Tài liệu trong repo: README module, ADR, comment "vì sao" |
| **Thông báo lỗi mơ hồ** | `Error: failed` → AI không biết sửa gì | Message nêu nguyên nhân + giá trị liên quan + cách sửa |
| **Lệnh dài, nhiều bước thủ công** | AI làm sai thứ tự | Gói vào script `package.json` hoặc `Makefile` |
| **Test chậm** | AI ngại chạy, hoặc chạy hết thời gian | Tách unit (nhanh) và e2e; test hẹp theo file |
| **Cảnh báo bị lờ đi** | Output đầy warning → AI không phân biệt lỗi mới | Giữ lint/typecheck/test **sạch 0 warning** |
| **Cấu hình môi trường khác nhau giữa máy** | AI chạy được trên máy này, máy kia hỏng | `.nvmrc`, `packageManager`, devcontainer nếu cần |

## 5. Code intelligence

Cài plugin code intelligence (LSP) cho TypeScript trong công cụ AI: AI tra định nghĩa/nơi dùng theo symbol và thấy lỗi type ngay sau khi sửa. Đặc biệt có lợi với codebase lớn ([mcp.md](mcp.md#5-code-intelligence-lsp)).

## 6. Chấm điểm nhanh

Mỗi mục đạt = 1 điểm. **≥ 12/15**: sẵn sàng. **8–11**: dùng được, cần cải thiện. **< 8**: ưu tiên sửa codebase trước khi đầu tư thêm vào skill/agent.

- [ ] TypeScript `strict`, không `any` ở ranh giới
- [ ] `pnpm verify` chạy được, sạch 0 lỗi 0 warning
- [ ] Test một file chạy < 10 giây
- [ ] Test tất định (không flaky)
- [ ] Chạy local bằng ≤ 3 lệnh, không cần secret thật
- [ ] Có seed / factory dữ liệu
- [ ] Cấu trúc theo feature/module, file ≤ 300 dòng
- [ ] Mỗi loại đơn vị code có mẫu chuẩn được chỉ định
- [ ] Không còn hai cách làm song song cho cùng một việc (hoặc legacy đã được đánh dấu)
- [ ] File generated tách riêng, được bảo vệ
- [ ] `CLAUDE.md` / `AGENTS.md` ≤ 200 dòng, cập nhật
- [ ] Hook format/lint + bảo vệ file nhạy cảm
- [ ] Rule lint có `message` hướng dẫn cách sửa; `eslint-disable` bắt buộc có lý do
- [ ] `permissions.deny` cho secret và lệnh phá huỷ
- [ ] Skill cho các việc lặp lại chính
- [ ] CI chạy cùng các kiểm tra như `pnpm verify`
