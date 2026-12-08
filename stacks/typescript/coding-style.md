# typescript: Coding Style

Áp dụng **thêm vào** [javascript/coding-style.md](../javascript/coding-style.md).

## 1. Không `any`

`any` tắt hoàn toàn kiểm tra kiểu và lây lan sang code khác.

```ts
// ❌
function parse(data: any) { return data.items.map((x: any) => x.id); }

// ✅ unknown + validate
const payloadSchema = z.object({ items: z.array(z.object({ id: z.string() })) });
function parse(data: unknown) {
  return payloadSchema.parse(data).items.map((item) => item.id);
}
```

Bắt buộc dùng `any` (thư viện thiếu type...) → `// eslint-disable-next-line @typescript-eslint/no-explicit-any -- lý do`.

## 2. Type assertion (`as`) và non-null (`!`)

`as` là nói dối compiler. Chỉ dùng khi bạn **biết chắc** hơn compiler và không có cách nào khác.

```ts
// ❌
const user = (await res.json()) as User;
const el = document.getElementById('root')!;

// ✅
const user = userSchema.parse(await res.json());
const el = document.getElementById('root');
if (!el) throw new Error('Root element not found');
```

`as const` và `satisfies` thì được khuyến khích:
```ts
const ROUTES = { home: '/', orders: '/orders' } as const;
const config = { port: 3000, host: 'localhost' } satisfies ServerConfig;
```

## 3. `type` vs `interface`

- **Thống nhất: dùng `type` mặc định** (làm được union, intersection, mapped type).
- Dùng `interface` khi cần **declaration merging** hoặc định nghĩa contract cho class `implements` (port trong Clean Architecture).
- Không tiền tố `I` (`IUser` ❌ → `User` ✅).

## 4. Không dùng `enum`, dùng union literal

`enum` sinh code runtime, có hành vi lạ (reverse mapping, numeric enum nhận số bất kỳ).

```ts
// ❌
enum OrderStatus { Paid = 'PAID', Shipped = 'SHIPPED' }

// ✅ union literal
type OrderStatus = 'PAID' | 'SHIPPED';

// ✅ cần cả giá trị runtime (dropdown, validate)
export const ORDER_STATUSES = ['PAID', 'SHIPPED'] as const;
export type OrderStatus = (typeof ORDER_STATUSES)[number];
// hoặc với Zod
export const orderStatusSchema = z.enum(['PAID', 'SHIPPED']);
export type OrderStatus = z.infer<typeof orderStatusSchema>;
```

## 5. Single source of truth cho type

Không định nghĩa type bằng tay rồi lại viết schema riêng. Suy type từ nguồn:

| Nguồn | Cách suy type |
|---|---|
| Zod schema | `z.infer<typeof schema>` |
| Hằng số | `typeof X`, `(typeof ARR)[number]`, `keyof typeof OBJ` |
| Prisma / Drizzle | type được generate |
| OpenAPI | `openapi-typescript` |
| Hàm | `ReturnType<typeof fn>`, `Parameters<typeof fn>` |

## 6. Discriminated union cho trạng thái

```ts
// ❌ nhiều field optional, trạng thái không hợp lệ vẫn biểu diễn được
type State = { loading: boolean; data?: User; error?: string };

// ✅ không thể có data và error cùng lúc
type State =
  | { status: 'loading' }
  | { status: 'success'; data: User }
  | { status: 'error'; error: string };

function render(state: State) {
  switch (state.status) {
    case 'loading': return 'Loading...';
    case 'success': return state.data.name;
    case 'error': return state.error;
    default: return assertNever(state); // compiler báo lỗi nếu thiếu case
  }
}

export function assertNever(value: never): never {
  throw new Error(`Unexpected value: ${JSON.stringify(value)}`);
}
```

## 7. Hàm

- **Kiểu trả về tường minh** cho hàm exported (giúp bắt lỗi sớm, đọc dễ, compile nhanh hơn). Hàm nội bộ ngắn có thể để suy luận.
- Tham số object có type riêng khi được tái sử dụng: `type CreateOrderParams = {...}`.
- Dùng `readonly` / `ReadonlyArray<T>` cho tham số không được sửa.

## 8. Generic

- Đặt tên có nghĩa khi có nhiều hơn 1: `TItem`, `TKey` thay vì `T`, `U`.
- Không dùng generic khi không cần: nếu `T` chỉ xuất hiện một lần trong chữ ký thì không cần generic.
- Ràng buộc bằng `extends`: `function getId<TEntity extends { id: string }>(e: TEntity)`.

## 9. Null / undefined

- Thống nhất dùng `undefined` cho "không có giá trị" trong code TS; `null` chỉ khi API/DB trả về.
- Field optional: `name?: string`, không `name: string | undefined` (trừ khi bắt buộc phải có key).
- Bật `noUncheckedIndexedAccess`: `arr[0]` có kiểu `T | undefined`, buộc phải kiểm tra.

## 10. Import / export type

```ts
import type { User } from './user.types';
import { createUser, type CreateUserInput } from './user.service';
```

## 11. Utility type hay dùng

`Partial`, `Required`, `Pick`, `Omit`, `Record`, `Readonly`, `NonNullable`, `Awaited`, `ReturnType`, `Parameters`.
Dùng `Pick`/`Omit` để tạo DTO từ entity thay vì copy field.

## 12. Lỗi trong `catch`

Biến trong `catch` có kiểu `unknown`. Thu hẹp trước khi dùng:

```ts
try { ... } catch (error) {
  if (error instanceof AppError) { ... }
  throw error;
}
```
