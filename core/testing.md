# Chiến lược test

## Mô hình: Testing Trophy

Ưu tiên test mang lại nhiều tự tin nhất trên mỗi công sức bỏ ra:

```
        ╱ E2E ╲            ít: luồng quan trọng nhất (login, thanh toán)
      ╱Integration╲        NHIỀU NHẤT: module + DB/API thật hoặc giả lập sát thật
     ╱    Unit     ╲       logic thuần: tính toán, parse, validate, util
    ╱ Static (TS, lint)╲   nền móng: bắt lỗi trước khi chạy
```

## Quy tắc

1. **Test hành vi, không test implementation.** Test qua public API của module; đổi code bên trong mà hành vi không đổi thì test không được vỡ.
2. **Cấu trúc AAA**: Arrange, Act, Assert, phân tách rõ ràng.
3. **Tên test đủ 3 phần**: *cái gì* được test, *trong điều kiện nào*, *kết quả mong đợi*. Đọc riêng dòng báo lỗi trong CI là hiểu chuyện gì hỏng, không cần mở code:
   ```ts
   describe('calculateDiscount', () => {                         // 1. cái gì
     it('when total exceeds 1,000,000 VND, returns 10% off', ...); // 2. điều kiện, 3. kết quả
     it('when total is negative, throws INVALID_TOTAL', ...);
   });
   ```
4. **Mỗi test độc lập**: không phụ thuộc thứ tự chạy, không dùng chung state có thể bị sửa.
5. **Mock ít nhất có thể.** Chỉ mock ranh giới bên ngoài (HTTP bên thứ 3, gửi email, thời gian). Ưu tiên DB thật (Testcontainers) hoặc MSW cho HTTP.
6. **Test không flaky.** Không `sleep` cố định; dùng fake timer hoặc chờ điều kiện.
7. **Bug fix phải kèm test** tái hiện bug đó.
8. **Coverage là chỉ số tham khảo, không phải mục tiêu.** Mức gợi ý là 80% cho logic nghiệp vụ; không ép 100%.
9. **Assert cả object kết quả** thay vì từng field rời rạc: một lần so sánh cho thấy toàn bộ khác biệt khi test hỏng.
   ```ts
   expect(res).toMatchObject({ status: 201, body: { id: expect.any(String), status: 'PENDING' } });
   ```
   Không dùng snapshot cho response API (xem [Snapshot test](#snapshot-test)).
10. **Kiểm tra lỗi bằng `rejects`**, không bọc try/catch trong test (try/catch dễ "pass" khi không có lỗi nào được ném):
    ```ts
    await expect(service.cancel(orderId)).rejects.toMatchObject({ code: 'ORDER_ALREADY_SHIPPED' });
    ```
11. **Không tắt xác thực khi test API.** Test dùng token thật ký bằng key dành riêng cho test; tắt middleware auth nghĩa là phần phân quyền không hề được test.

## Cái gì BẮT BUỘC có test

- Logic nghiệp vụ (tính tiền, phân quyền, chuyển trạng thái).
- Hàm util dùng chung.
- API endpoint: happy path + lỗi chính (400, 401/403, 404).
- Bug đã từng xảy ra.

## Test backend: kiểm tra đủ 5 đầu ra

Một API hay handler có thể tạo ra 5 loại kết quả. Test cho mỗi luồng quan trọng phải kiểm tra **những đầu ra mà luồng đó thật sự có**:

| # | Đầu ra | Kiểm tra thế nào |
|---|---|---|
| 1 | **Response** | Status + body (+ header quan trọng) |
| 2 | **Trạng thái dữ liệu mới** | Đọc lại **qua API công khai** (ví dụ `GET` sau `POST`), không query thẳng DB nếu tránh được |
| 3 | **Lời gọi ra dịch vụ ngoài** | Gọi đúng endpoint **và body đúng schema** (dùng MSW/nock bắt request rồi kiểm tra nội dung) |
| 4 | **Message gửi vào queue** | Đúng topic, đúng payload; dùng fake queue hoặc spy trên publisher |
| 5 | **Log/metric quan trọng** | Chỉ với sự kiện mà vận hành phụ thuộc vào (ví dụ log `error` khi thanh toán lỗi) |

Bổ sung cho tích hợp quan trọng (thanh toán, gửi đơn sang đối tác):

- **Mô phỏng lỗi mạng**: timeout, `503` rồi retry thành công, response sai định dạng. Code xử lý lỗi là code ít được chạy nhất nên phải được test.
- **Kiểm tra tác dụng phụ ngoài ý muốn**: thao tác trên bản ghi A không được làm thay đổi bản ghi B. Ví dụ: tạo 2 đơn, xoá 1 đơn, kiểm tra đơn còn lại vẫn nguyên; tenant A không đọc được dữ liệu tenant B.

## Mock

- Mock **khai báo ngay trong file test** dùng nó, để người đọc thấy được toàn bộ bối cảnh. Mock dùng cho mọi test (ví dụ chặn mạng) mới đặt trong file setup chung.
- Reset mock trước mỗi test: bật `restoreMocks: true` (Vitest/Jest) thay vì tự gọi tay.
- Mock có type (`vi.mocked(fn)`, `vi.fn<typeof sendEmail>()`), để khi chữ ký hàm thật thay đổi thì test báo lỗi compile.
- Chỉ mock ranh giới bên ngoài (xem quy tắc 5). Mock module nội bộ là dấu hiệu đang test implementation.

## Message queue

- **Idempotency**: gửi cùng một message 2 lần → kết quả như gửi 1 lần (queue thực tế giao "ít nhất một lần").
- **Message sai định dạng**: bị từ chối, đẩy vào dead-letter queue, không làm consumer crash vòng lặp.
- **Ack/nack**: xử lý thành công thì ack; lỗi tạm thời thì nack để retry; lỗi vĩnh viễn thì không retry vô hạn.
- Phần lớn test dùng **fake queue** trong bộ nhớ (nhanh); một vài test tích hợp chạy với broker thật (Testcontainers) để kiểm tra cấu hình.

## Vị trí file test

Đặt cạnh file được test: `price.ts` ↔ `price.test.ts`. Test E2E để riêng trong `e2e/` hoặc `tests/e2e/`.

## Dữ liệu test: dùng factory

Không copy-paste object lớn trong từng test. Dùng **factory** có giá trị mặc định hợp lệ, test chỉ ghi đè field quan trọng:

```ts
// src/testing/factories/order.factory.ts
let sequence = 0;

export function buildOrder(overrides: Partial<Order> = {}): Order {
  sequence += 1;
  return {
    id: `ord_${sequence}`,
    code: `DH${String(sequence).padStart(6, '0')}`,
    status: 'AWAITING_PAYMENT',
    total: { amount: 150_000, currency: 'VND' },
    createdAt: '2026-01-01T00:00:00Z',
    ...overrides,
  };
}

// trong test: chỉ nêu điều quan trọng với test đó
const paidOrder = buildOrder({ status: 'PAID' });
```

- Factory đặt ở `src/testing/factories/` (FE) hoặc `test/factories/` (BE); tái sử dụng cho MSW handler và seed dev.
- Test tích hợp với DB: factory có hàm `createOrder()` ghi thẳng vào DB test.
- Có thể dùng `@faker-js/faker` cho dữ liệu đa dạng, nhưng **cố định seed** (`faker.seed(1)`) để test ổn định.
- Thời gian trong test: cố định bằng fake timer (`vi.setSystemTime`), không phụ thuộc giờ chạy.
- **Mỗi test tự tạo dữ liệu nó cần.** Không dựa vào bản ghi do test khác tạo. Chỉ seed sẵn **dữ liệu tra cứu** ít thay đổi (quốc gia, tiền tệ, vai trò).
- **Field unique** (email, mã đơn, slug): thêm hậu tố ngẫu nhiên để test chạy song song không đụng nhau:
  ```ts
  const email = `buyer-${crypto.randomUUID().slice(0, 8)}@test.local`;
  ```
- **Dọn dữ liệu**: chọn **một** chiến lược cho cả repo và ghi vào README test:
  - *Dọn sau toàn bộ test* (xoá DB/container khi xong): nhanh, dễ, hợp khi mỗi test đã tự tạo dữ liệu với giá trị unique như trên.
  - *Dọn sau mỗi test* (transaction rollback hoặc truncate): cô lập tuyệt đối, chậm hơn, khó dùng khi code tự mở transaction.

## Snapshot test

| ✅ Dùng | ❌ Không dùng |
|---|---|
| Output nhỏ, ổn định: chuỗi format, cấu trúc JSON serialize, lỗi validate | Snapshot cả component lớn / cả trang |
| Inline snapshot (`toMatchInlineSnapshot`) để đọc ngay trong test | Snapshot thay cho assertion có chủ đích |

Quy tắc: snapshot thay đổi phải được **đọc và hiểu** trong review; không `-u` cập nhật hàng loạt cho xong.

## Kỹ thuật nâng cao (tuỳ chọn)

Không bắt buộc cho mọi dự án. Dùng khi đáp ứng điều kiện ở cột "Khi nào":

| Kỹ thuật | Công cụ | Khi nào | Lưu ý |
|---|---|---|---|
| **Mutation testing**: cố ý sửa code xem test có bắt được không | Stryker | Module lõi: tiền, phân quyền, tính giá | Chạy chậm → chạy định kỳ (hằng tuần) hoặc chỉ trên file thay đổi, không chạy mỗi PR |
| **Property-based testing**: sinh hàng nghìn input ngẫu nhiên, kiểm tra tính chất luôn đúng | fast-check | Hàm thuần phức tạp: parse, serialize, tính tiền, chuyển múi giờ | Viết tính chất kiểu "parse(format(x)) === x", "tổng không âm" |
| **Fuzz input**: bắn chuỗi "độc" vào API | Danh sách [big-list-of-naughty-strings](https://github.com/minimaxir/big-list-of-naughty-strings) | API public hoặc nhạy cảm | Xem [security.md](security.md#input) |
| **Visual regression** | Playwright `toHaveScreenshot`, Chromatic | Có design system riêng | Xem [react/tooling.md](../stacks/react/tooling.md#visual-regression-tuỳ-chọn) |
| **Load test** | k6 | Trước khi ra mắt hoặc thay đổi lớn về hiệu năng | Xem [performance.md](performance.md#6-load-test) |
