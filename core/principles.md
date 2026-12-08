# Nguyên tắc chung

Áp dụng cho mọi stack. Khi phân vân, quay lại đây.

## 1. Code là để người đọc

Code được đọc nhiều hơn được viết hàng chục lần. Tối ưu cho người đọc tiếp theo (thường là chính bạn sau 6 tháng).

- Ưu tiên **rõ ràng** hơn **ngắn gọn** hay **thông minh**.
- Một hàm làm **một việc**, ở **một mức trừu tượng**.
- Nếu cần comment để giải thích code *làm gì*, hãy viết lại code. Comment để giải thích *vì sao*.

```ts
// ❌ Cần comment mới hiểu
// kiểm tra user active và đã xác thực email và không bị khoá
if (u.s === 1 && u.ev && !u.l) { ... }

// ✅ Code tự giải thích
const canLogin = user.isActive && user.isEmailVerified && !user.isLocked;
if (canLogin) { ... }
```

## 2. KISS: Keep It Simple

Giải pháp đơn giản nhất chạy đúng là giải pháp tốt nhất. Đừng thêm abstraction, pattern, hay layer khi chưa có nhu cầu thật.

## 3. YAGNI: You Aren't Gonna Need It

Không viết code cho yêu cầu "có thể sẽ cần". Cái chưa cần thì chưa làm; khi cần, refactor.

## 4. DRY nhưng đừng quá tay

Trùng lặp **kiến thức** (business rule) phải gom về một chỗ. Trùng lặp **hình dạng code** thì chưa chắc.
Quy tắc **Rule of Three**: lặp lần thứ 3 mới trừu tượng hoá. Abstraction sai tệ hơn code lặp.

## 5. SOLID (áp dụng thực dụng)

| Nguyên tắc | Ý nghĩa thực tế |
|---|---|
| **S**ingle Responsibility | Một module chỉ có một lý do để thay đổi |
| **O**pen/Closed | Thêm tính năng bằng cách thêm code, hạn chế sửa code đang chạy ổn |
| **L**iskov Substitution | Class con dùng thay class cha được mà không vỡ |
| **I**nterface Segregation | Interface nhỏ, đúng nhu cầu; không ép implement thứ không dùng |
| **D**ependency Inversion | Logic nghiệp vụ phụ thuộc vào interface, không phụ thuộc vào DB/framework cụ thể |

## 6. Hàm

- Ngắn: nên dưới ~30 dòng. Dài hơn thì cân nhắc tách.
- Tham số: tối đa 3; nhiều hơn thì dùng object.
- Không dùng tham số boolean để rẽ nhánh hành vi (`createUser(data, true)`). Tách thành 2 hàm.
- Tránh side effect ẩn. Hàm tên `getX` không được ghi dữ liệu.
- **Early return** thay vì lồng `if` sâu.

```ts
// ❌
function process(order) {
  if (order) {
    if (order.items.length > 0) {
      if (order.isPaid) {
        ship(order);
      }
    }
  }
}

// ✅
function process(order) {
  if (!order) return;
  if (order.items.length === 0) return;
  if (!order.isPaid) return;
  ship(order);
}
```

## 7. Bất biến (immutability) mặc định

Ưu tiên `const`, tạo object mới thay vì sửa object cũ. Dữ liệu ít thay đổi thì ít bug.

## 8. Fail fast

Validate input ở biên hệ thống (API, form, đọc file, biến môi trường). Lỗi phát hiện càng sớm càng rẻ.
Xem [error-handling.md](error-handling.md).

Thứ tự ưu tiên khi phát hiện lỗi: **lúc compile (TypeScript) → lúc build → lúc khởi động app → lúc chạy**.
Ví dụ: registry tự tìm module mà gặp module thiếu file bắt buộc thì **throw lúc build**, không lặng lẽ bỏ qua rồi để người dùng gặp trang trắng ([architecture/frontend.md](../architecture/frontend.md#auto-discovery-thêm-module--thêm-folder)).

## 9. Boy Scout Rule

Rời khỏi đoạn code sạch hơn lúc bạn đến. Refactor nhỏ, đi kèm thay đổi liên quan; refactor lớn thì tách PR riêng.

## 10. Magic number / string

Không để số hay chuỗi "bí ẩn" trong code. Đặt tên cho chúng.

```ts
// ❌
setTimeout(retry, 86400000);

// ✅
const ONE_DAY_MS = 24 * 60 * 60 * 1000;
setTimeout(retry, ONE_DAY_MS);
```
