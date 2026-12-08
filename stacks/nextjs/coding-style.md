# nextjs: Coding Style

Áp dụng **thêm vào** [react/coding-style.md](../react/coding-style.md).

> ⚠️ Next.js thay đổi nhanh (cache, API async...). Khi nâng phiên bản, đọc release notes và cập nhật file này.

## 1. Server Component vs Client Component

| Cần | Loại |
|---|---|
| Fetch dữ liệu, truy cập DB/secret, nội dung tĩnh, SEO | **Server Component** (mặc định) |
| `useState`, `useEffect`, event handler (`onClick`), browser API, thư viện chỉ chạy client | **Client Component** (`'use client'`) |

```tsx
// ❌ cả trang thành client chỉ vì một nút
'use client';
export default function OrderPage() { ... }

// ✅ trang là server, chỉ nút là client
// app/orders/[id]/page.tsx (Server Component)
export default async function OrderPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const order = await getOrder(id);
  return (
    <>
      <OrderDetail order={order} />
      <CancelOrderButton orderId={order.id} />   {/* 'use client' bên trong */}
    </>
  );
}
```

- Truyền từ Server → Client chỉ dữ liệu **serializable** và **tối thiểu** (không truyền cả object user có field nhạy cảm).
- Server Component có thể được truyền làm `children` cho Client Component.

## 2. Data fetching

- Fetch ở Server Component, gần nơi dùng; Next.js dedupe request giống nhau.
- **Không** gọi Route Handler của chính app (`fetch('/api/...')`) từ Server Component; gọi thẳng hàm data.
- Fetch song song khi độc lập (`Promise.all`); dùng `Suspense` để stream phần chậm.
- Tầng truy cập dữ liệu (DAL) tập trung trong `features/<x>/server/` hoặc `src/server/`, có kiểm tra auth bên trong:

```ts
// features/orders/server/queries.ts
import 'server-only';

export async function getOrder(id: string) {
  const session = await requireSession();           // ném lỗi nếu chưa đăng nhập
  const order = await db.order.findUnique({ where: { id } });
  if (!order || order.userId !== session.userId) notFound();
  return toOrderDto(order);                          // chỉ trả field an toàn
}
```

- Client Component cần dữ liệu tương tác (polling, infinite scroll) → TanStack Query gọi Route Handler.

## 3. Server Actions

Server Action là **endpoint public**. Bất kỳ ai cũng có thể gọi nó trực tiếp.

```ts
// features/orders/server/actions.ts
'use server';

export async function cancelOrder(input: unknown) {
  const session = await requireSession();                 // 1. xác thực
  const { orderId } = cancelOrderSchema.parse(input);      // 2. validate
  const order = await db.order.findUnique({ where: { id: orderId } });
  if (order?.userId !== session.userId) throw new ForbiddenError(); // 3. phân quyền
  await ordersService.cancel(orderId);                     // 4. nghiệp vụ
  revalidatePath(`/orders/${orderId}`);                    // 5. làm mới cache
  return { ok: true as const };
}
```

- Dùng Server Action cho **mutation từ form/UI của chính app**.
- Dùng **Route Handler** (`app/api/.../route.ts`) cho: webhook, API cho client bên ngoài (mobile), endpoint cần HTTP method/header cụ thể.
- Trả về kết quả dạng `{ ok: true, data } | { ok: false, error }` cho lỗi nghiệp vụ dự đoán được; `throw` cho lỗi không mong đợi.
- **Server Action chỉ nằm trong `features/<x>/server/actions.ts`.** Không viết `'use server'` inline trong component hay ở file khác; tìm action của một feature chỉ cần mở một file. Ép bằng lint:
  ```js
  {
    files: ['src/**/*.{ts,tsx}'],
    ignores: ['src/features/*/server/actions.ts'],
    rules: { 'no-restricted-syntax': ['error', {
      selector: "ExpressionStatement[directive='use server']",
      message: 'Server Action chỉ được đặt trong features/<x>/server/actions.ts. Xem stacks/nextjs/coding-style.md#3-server-actions',
    }] },
  },
  ```
  (nhớ gộp với các selector `no-restricted-syntax` khác, xem lưu ý ghi đè ở [javascript/tooling.md](../javascript/tooling.md#eslintconfigjs-js-thuần))

### Một action client duy nhất

Khi có từ 5 action trở lên, các bước 1–3 ở ví dụ trên bị lặp lại. Dùng **một action client** dùng chung (ví dụ [next-safe-action](https://next-safe-action.dev/)) để mọi action có sẵn: validate input, lấy session, xử lý lỗi thống nhất.

```ts
// src/lib/safe-action.ts
import 'server-only';
import { createSafeActionClient } from 'next-safe-action';

/** Lỗi được phép hiện nguyên văn cho người dùng. */
export class ActionError extends Error {}

export const actionClient = createSafeActionClient({
  handleServerError(error) {
    if (error instanceof ActionError) return error.message;
    logger.error({ err: error }, 'Unhandled server action error');   // lỗi khác: log đầy đủ
    return 'Đã có lỗi xảy ra, vui lòng thử lại.';                    // ...và trả message chung
  },
});

export const authActionClient = actionClient.use(async ({ next }) => {
  const session = await requireSession();
  return next({ ctx: { session } });
});
```

```ts
// features/orders/server/actions.ts
'use server';

export const cancelOrder = authActionClient
  .inputSchema(cancelOrderSchema)            // v7 dùng .schema(...)
  .action(async ({ parsedInput: { orderId }, ctx: { session } }) => {
    const order = await ordersRepo.findById(orderId);
    if (order?.userId !== session.userId) throw new ActionError('Bạn không có quyền huỷ đơn này.');
    await ordersService.cancel(orderId);
    revalidateTag(ordersTags.detail(orderId));
  });
```

- Không gọi `createSafeActionClient` ở chỗ khác; mọi action dùng `actionClient` hoặc `authActionClient`.
- Không tự dùng thư viện cũng được, nhưng phải có **một** hàm bọc chung làm đúng các việc trên.
- API của thư viện đổi theo phiên bản chính; kiểm tra tài liệu khi áp dụng.

## 4. Cache & revalidate

- Ghi rõ chiến lược cache cho mỗi trang/dữ liệu: tĩnh, ISR (`revalidate`), hay động.
- Sau mutation: `revalidatePath` / `revalidateTag` / `updateTag` (tuỳ phiên bản).
- Dữ liệu theo user (giỏ hàng, profile) **không được cache chung**.
- **Cache tag khai báo tập trung** trong `features/<x>/server/tags.ts`, không viết chuỗi tag rời rạc (gõ sai một ký tự là cache không bao giờ được làm mới):
  ```ts
  // features/orders/server/tags.ts
  export const ordersTags = {
    all: 'orders',
    list: (userId: string) => `orders:list:${userId}`,
    detail: (orderId: string) => `orders:detail:${orderId}`,
  } as const;
  ```
  Nơi đọc (`fetch(..., { next: { tags: [...] } })`, `cacheTag(...)`) và nơi làm mới (`revalidateTag(...)`) đều import từ file này.
- **Route health check không được prerender hay cache.** Nếu build ra trang tĩnh, `/health` luôn trả "OK" kể cả khi DB chết:
  ```ts
  // app/health/ready/route.ts  (readiness: kiểm tra phụ thuộc; /health liveness thì bỏ dòng query DB)
  import { connection } from 'next/server';

  export async function GET() {
    await connection();                       // ép route chạy động mỗi request (Next 15+)
    await db.$queryRaw`SELECT 1`;
    return Response.json({ status: 'ok' });
  }
  ```
  Kiểm tra trong output của `next build`: route phải có ký hiệu **ƒ (Dynamic)**, không phải ○ (Static).

## 5. Routing

- Route group `(marketing)`, `(dashboard)` để chia layout mà không ảnh hưởng URL.
- `loading.tsx` cho route có fetch chậm; `error.tsx` (Client Component) cho lỗi; `not-found.tsx` + `notFound()` cho 404.
- Bảo vệ route: kiểm tra ở `middleware.ts`/`proxy.ts` **chỉ để redirect nhanh**; vẫn phải kiểm tra quyền ở DAL/Server Action.

## 6. Bảo mật

- File/hàm chỉ chạy server: `import 'server-only'` để build lỗi nếu lỡ import vào client.
- Biến môi trường: secret **không** có tiền tố `NEXT_PUBLIC_`. Validate env bằng Zod (`@t3-oss/env-nextjs` hoặc tự viết).
- Không trả entity DB trực tiếp cho client; map qua DTO.
- Cấu hình security headers trong `next.config.ts` (`headers()`), CSP nếu có thể.

## 7. Hiệu năng & SEO

- `next/image` cho ảnh, `next/font` cho font, `next/link` cho điều hướng nội bộ.
- **Mọi ảnh đi qua một component `<Img>`** (`src/components/ui/img.tsx`) bọc `next/image`, để cấu hình chung một chỗ (placeholder, xử lý lỗi tải ảnh, `alt` bắt buộc). Ảnh responsive (`fill` hoặc chiều rộng theo màn hình) **bắt buộc có `sizes`**; thiếu `sizes` trình duyệt sẽ tải ảnh to nhất:
  ```tsx
  type ImgProps = Omit<ImageProps, 'alt'> & { alt: string } & (
    { fill: true; sizes: string } | { fill?: false; width: number; height: number }
  );
  ```
  Chặn import `next/image` ở nơi khác bằng `no-restricted-imports` (`paths: [{ name: 'next/image', message: 'Dùng <Img> từ @/components/ui/img' }]`), tắt rule cho chính file `img.tsx`.
- `export const metadata` hoặc `generateMetadata` cho mọi trang public.
- Thư viện nặng chỉ dùng ở client → `dynamic(() => import(...), { ssr: false })`.
- Theo dõi Core Web Vitals (LCP, INP, CLS).
- Render tất định để tránh lỗi hydration (không `Date.now()`, `Math.random()`, `window` trong render; cố định `timeZone` khi format): xem [react/coding-style.md](../react/coding-style.md#11-ssr--ssg-render-tất-định-tránh-lỗi-hydration).

## 8. Default export

`page.tsx`, `layout.tsx`, `loading.tsx`, `error.tsx`, `not-found.tsx`, `route.ts` theo quy ước của Next.js (default export / named export `GET`, `POST`...). Mọi file khác dùng **named export**.
