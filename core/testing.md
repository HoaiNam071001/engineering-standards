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
3. **Tên test mô tả hành vi** theo dạng *"khi [điều kiện] thì [kết quả]"*:
   ```ts
   describe('calculateDiscount', () => {
     it('returns 10% off when order total exceeds 1,000,000 VND', () => { ... });
     it('throws when total is negative', () => { ... });
   });
   ```
4. **Mỗi test độc lập**: không phụ thuộc thứ tự chạy, không dùng chung state có thể bị sửa.
5. **Mock ít nhất có thể.** Chỉ mock ranh giới bên ngoài (HTTP bên thứ 3, gửi email, thời gian). Ưu tiên DB thật (Testcontainers) hoặc MSW cho HTTP.
6. **Test không flaky.** Không `sleep` cố định; dùng fake timer hoặc chờ điều kiện.
7. **Bug fix phải kèm test** tái hiện bug đó.
8. **Coverage là chỉ số tham khảo, không phải mục tiêu.** Mức gợi ý là 80% cho logic nghiệp vụ; không ép 100%.

## Cái gì BẮT BUỘC có test

- Logic nghiệp vụ (tính tiền, phân quyền, chuyển trạng thái).
- Hàm util dùng chung.
- API endpoint: happy path + lỗi chính (400, 401/403, 404).
- Bug đã từng xảy ra.

## Vị trí file test

Đặt cạnh file được test: `price.ts` ↔ `price.test.ts`. Test E2E để riêng trong `e2e/` hoặc `tests/e2e/`.
