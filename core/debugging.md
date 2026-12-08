# Debugging

Hai phần:
- **A. Quy trình debug** (áp dụng cho mọi người)
- **B. Debug cùng AI (Claude, Copilot, Cursor...) tiết kiệm token**: đưa đúng và đủ thông tin, không đưa thừa

---

## Phần A: Quy trình debug

### 6 bước

| # | Bước | Làm gì | Kết quả cần có |
|---|---|---|---|
| 1 | **Tái hiện** | Tìm các bước tái hiện ổn định nhất, nhỏ nhất | "Làm X → Y, mong đợi Z" |
| 2 | **Thu thập** | Lỗi chính xác, stack trace, `requestId`, log quanh thời điểm lỗi, môi trường, version | Bằng chứng, không phải phỏng đoán |
| 3 | **Khoanh vùng** | Chia đôi: FE hay BE? Request đi chưa? Dữ liệu sai từ đâu? `git bisect` nếu trước đây chạy đúng | File/hàm nghi ngờ |
| 4 | **Giả thuyết** | Đưa ra 1 giả thuyết cụ thể, kiểm chứng bằng 1 thí nghiệm nhỏ | Xác nhận hoặc loại bỏ |
| 5 | **Sửa nguyên nhân gốc** | Sửa chỗ gây ra lỗi, không vá triệu chứng | Diff nhỏ, đúng chỗ |
| 6 | **Chống tái phát** | Viết test tái hiện bug (đỏ → xanh), thêm log/validate nếu thiếu | Test + PR `fix(scope): ...` |

> Không sửa mò. Nếu sửa 2 lần mà chưa được, quay lại bước 2–3: bạn đang thiếu thông tin chứ không thiếu code.

### Công cụ

| Nơi | Công cụ |
|---|---|
| Frontend | DevTools: Network (request/response, status), Console, Sources (breakpoint), React DevTools, TanStack Query Devtools |
| Backend | Debugger (VS Code `launch.json`, `node --inspect`), log có `requestId`, `EXPLAIN ANALYZE` cho query chậm |
| Production | Sentry (stack trace + breadcrumb), log tập trung (tìm theo `requestId`), tracing (OpenTelemetry) |
| Lịch sử | `git log -p -- <file>`, `git blame`, `git bisect` |

### Quy tắc

- **Breakpoint thay vì `console.log`**. Nếu dùng `console.log` tạm thời thì **xoá trước khi commit** (ESLint `no-console` sẽ cảnh báo).
- Log debug tạm có tiền tố dễ tìm để xoá: `console.log('[DEBUG-SHOP-123]', value)`.
- Không debug trực tiếp trên production DB. Sao chép dữ liệu (đã ẩn thông tin nhạy cảm) về local/staging.
- Lỗi chỉ xảy ra ở production → kiểm tra khác biệt: env, dữ liệu, version, timezone, tải đồng thời.
- Bug khó (mất > 2 giờ) → ghi lại nguyên nhân và cách tìm ra trong mô tả PR, để lần sau người khác (và AI) không phải tìm lại từ đầu.

---

## Phần B: Debug cùng AI, tiết kiệm token

Token là chi phí **và** là giới hạn ngữ cảnh: càng nhiều thông tin thừa, AI càng dễ "lạc" và trả lời kém. Mục tiêu: **ít token nhất mà đủ để AI hiểu đúng**.

### B1. Chuẩn bị trước khi hỏi

1. **Tự làm bước 1–3 của Phần A trước**: tái hiện, lấy lỗi chính xác, khoanh vùng sơ bộ. Đừng giao cả việc "tìm xem lỗi ở đâu" cho AI khi bạn chỉ cần 2 phút để biết.
2. **Một bug một phiên (session).** Xong bug thì mở phiên mới (`/clear` trong Claude Code), không kéo dài một cuộc hội thoại qua nhiều việc.
3. Dự án có file `CLAUDE.md` (hoặc `AGENTS.md`) mô tả ngắn cấu trúc, lệnh chạy, quy ước; AI không phải khám phá lại mỗi lần. Mẫu: [templates/CLAUDE.template.md](../templates/CLAUDE.template.md).

### B2. Mẫu yêu cầu debug (copy và điền)

```markdown
**Lỗi**: <1 câu mô tả>
**Tái hiện**: 1) ... 2) ... 3) ...
**Mong đợi**: ...   **Thực tế**: ...
**Thông báo lỗi** (nguyên văn, đã rút gọn):
<dòng lỗi + 5–15 dòng stack trace đầu, CHỈ phần thuộc code của mình>
**Nghi ngờ**: `src/features/orders/api/get-orders.ts:42` (hoặc "chưa rõ")
**Đã thử**: ... → kết quả ...
**Phạm vi**: chỉ sửa trong <file/folder>, không refactor chỗ khác
```

### B3. Đưa gì / không đưa gì

| ✅ Đưa | ❌ Không đưa |
|---|---|
| Thông báo lỗi **nguyên văn** | "Nó bị lỗi", "không chạy" |
| 5–15 dòng stack trace đầu, phần thuộc code của mình | Toàn bộ stack trace 200 dòng có `node_modules` |
| Đường dẫn **file:dòng** cụ thể | "Xem cả project giúp tôi" |
| Đoạn code liên quan (hàm đó + type nó dùng) | Nguyên file 800 dòng, cả folder |
| Log đã lọc (`grep requestId`, `tail -50`) | Cả file log, output build đầy đủ |
| Request/response cụ thể (đã che token) | HAR file, dump DB |
| Version của thư viện liên quan | `package-lock.json`, `pnpm-lock.yaml` |
| Diff gần nhất nếu lỗi mới xuất hiện (`git diff HEAD~1 -- <file>`) | Toàn bộ `git log` |

> ⚠️ Luôn **che secret, token, thông tin cá nhân** trước khi dán (xem [security.md](security.md)).

### B4. Lệnh lọc nhanh trước khi đưa cho AI

```bash
# chỉ lấy lỗi + vài dòng ngữ cảnh
pnpm test -- orders 2>&1 | grep -A 15 -m 3 "FAIL\|Error"
pnpm build 2>&1 | grep -B 2 -A 8 "error" | head -60
pnpm exec tsc --noEmit 2>&1 | head -30

# log theo 1 request
grep "req_8f2a" logs/app.log | tail -50

# stack trace bỏ node_modules
node app.js 2>&1 | grep -v node_modules | head -30

# chỉ phần code đã đổi
git diff --stat && git diff -- src/features/orders
```

### B5. Khi AI tự đọc code (Claude Code, Cursor agent)

Hướng dẫn AI làm việc tiết kiệm (ghi vào `CLAUDE.md` của dự án):

- **Tìm trước, đọc sau**: dùng `grep`/`rg` hoặc tìm theo tên symbol để tìm chỗ liên quan, rồi chỉ đọc **đoạn dòng cần thiết**, không đọc nguyên file lớn.
- **Chạy test hẹp**: `pnpm vitest run src/features/orders`, không chạy cả bộ test mỗi lần.
- **Lọc output lệnh** (như B4) trước khi đọc kết quả.
- **Không đọc**: `node_modules/`, `dist/`, `.next/`, `coverage/`, lockfile, file sinh tự động, ảnh/binary.
- **Nêu giả thuyết trước khi sửa**; mỗi lần chỉ sửa 1 chỗ, chạy lại test hẹp.
- **Diff nhỏ**: chỉ sửa trong phạm vi bug; refactor để PR khác.
- Phiên dài → tóm tắt tiến độ vào file ghi chú (`.notes/debug-SHOP-123.md`) rồi mở phiên mới với bản tóm tắt.

### B6. Code dễ debug = tốn ít token hơn

Những quy tắc trong bộ chuẩn này cũng giúp AI làm việc rẻ hơn:

| Quy tắc | Vì sao tiết kiệm token |
|---|---|
| File ≤ 300 dòng, component ≤ 250 ([code-organization.md](code-organization.md)) | AI chỉ cần đọc file nhỏ đúng chỗ |
| Tổ chức theo feature, có `index.ts` | Tìm đúng folder ngay, không phải quét cả repo |
| Tên rõ nghĩa ([naming.md](naming.md)) | `grep` tìm trúng ngay lần đầu |
| Lỗi có `code` + `requestId` ([error-handling.md](error-handling.md)) | Tìm lỗi trong log và code chỉ bằng một chuỗi |
| Type chặt, không `any` | Lỗi bị bắt lúc compile, thông báo lỗi chỉ đúng dòng |
| Test cạnh file nguồn | Chạy test hẹp đúng phạm vi |
| `CLAUDE.md` ngắn gọn | Không phải khám phá lại dự án mỗi phiên |

### B7. Chọn đúng việc cho AI

| Hợp với AI | Tự làm nhanh hơn |
|---|---|
| Giải thích lỗi lạ, stack trace khó đọc | Lỗi chính tả, import thiếu mà IDE đã chỉ ra |
| Tìm nguyên nhân khi đã khoanh vùng được vài file | Bug chưa tái hiện được (cần bạn thu thập thêm dữ liệu) |
| Viết test tái hiện bug | Thay đổi cấu hình hạ tầng, dữ liệu production |
| Đề xuất 2–3 giả thuyết để kiểm chứng | |
