# Quy tắc đặt tên

Tên tốt là tài liệu tốt nhất. Dành thời gian cho tên là đáng.

## Nguyên tắc

- **Rõ nghĩa, nói đúng ý định**: `elapsedTimeInDays`, không phải `d`.
- **Phát âm được, tìm kiếm được**: tránh viết tắt tự chế (`usrMgrSvc`).
- **Nhất quán**: đã dùng `fetch` thì đừng lẫn `get` / `retrieve` / `load` cho cùng một khái niệm.
- **Dùng từ vựng nghiệp vụ** (ubiquitous language): nếu business gọi là "đơn hàng" thì code là `Order`, không phải `Purchase`.
- **Tiếng Anh** cho mọi định danh trong code. Comment và tài liệu có thể dùng tiếng Việt.
- **Độ dài tỉ lệ với phạm vi**: biến vòng lặp ngắn có thể là `i`; biến dùng xuyên module phải đầy đủ.

## Theo loại

| Loại | Quy tắc | Ví dụ |
|---|---|---|
| Biến, hàm | `camelCase` | `userCount`, `calculateTotal()` |
| Class, type, interface, component | `PascalCase` | `UserService`, `OrderStatus`, `UserCard` |
| Hằng số thật (cấu hình, giá trị cố định toàn cục) | `UPPER_SNAKE_CASE` | `MAX_RETRY_COUNT` |
| Tên file / folder | `kebab-case` (trừ khi stack có quy ước khác) | `user-service.ts`, `order-list/` |
| Biến môi trường | `UPPER_SNAKE_CASE` | `DATABASE_URL` |
| Bảng DB, cột DB | `snake_case` | `order_items`, `created_at` |

## Tiền tố / hậu tố có nghĩa

| Mục đích | Quy ước | Ví dụ |
|---|---|---|
| Boolean | `is`, `has`, `can`, `should` | `isActive`, `hasPermission`, `canEdit` |
| Hàm trả về boolean | như trên | `isValidEmail(email)` |
| Hàm hành động | động từ đứng đầu | `createUser`, `sendEmail`, `parseDate` |
| Event handler | `handle` + sự kiện | `handleSubmit`, `handleUserCreated` |
| Prop callback | `on` + sự kiện | `onSubmit`, `onChange` |
| Collection | số nhiều | `users`, `orderItems` |
| Map / lookup | `xByY` | `userById`, `pricesByCurrency` |
| Đơn vị | hậu tố đơn vị | `timeoutMs`, `sizeInBytes`, `priceVnd` |

## Tránh

- ❌ Tên chung chung: `data`, `info`, `temp`, `obj`, `item`, `value`, `result` (trừ khi phạm vi rất hẹp).
- ❌ Tên đánh số: `user1`, `user2`, `handleClick2`.
- ❌ Hungarian notation: `strName`, `arrUsers`, `IUser` (với TS, không dùng tiền tố `I` cho interface).
- ❌ Phủ định kép: `isNotDisabled` → dùng `isEnabled`.
- ❌ Tên nói dối: hàm `getUser()` mà lại tạo user nếu chưa có → đặt `getOrCreateUser()`.
