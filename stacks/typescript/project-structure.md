# typescript: Cấu trúc dự án

Cấu trúc thư mục cụ thể theo framework: xem [react](../react/project-structure.md), [nextjs](../nextjs/project-structure.md), [nodejs](../nodejs/project-structure.md). File này chỉ ghi phần riêng của TS.

## Đặt type ở đâu

| Loại type | Vị trí |
|---|---|
| Type chỉ dùng trong 1 file | Ngay trong file đó |
| Type của 1 module/feature | `<module>/<module>.types.ts` hoặc `features/<x>/types/` |
| Type dùng chung toàn app | `src/types/` |
| Type hợp đồng API dùng chung FE ↔ BE | `packages/contracts` (xem [monorepo.md](../../architecture/monorepo.md)) |
| Khai báo cho thư viện thiếu type / mở rộng global | `src/types/*.d.ts` |

Không gom mọi type vào một file `types.ts` khổng lồ.

## Path alias

Dùng alias `@/` trỏ tới `src/` để tránh `../../../`:

```json
// tsconfig.json
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": { "@/*": ["./src/*"] }
  }
}
```

```ts
// ❌
import { formatPrice } from '../../../utils/format-price';
// ✅
import { formatPrice } from '@/utils/format-price';
```

> Bundler (Vite, Next.js) cần cấu hình alias tương ứng: `vite-tsconfig-paths`, Next.js tự đọc `paths`. Backend dùng `tsx`/`tsup`/SWC có hỗ trợ alias, hoặc dùng subpath imports (`"imports": { "#/*": "./src/*" }` trong `package.json`).

## File tsconfig

```
tsconfig.json          # cấu hình chính (IDE + typecheck)
tsconfig.build.json    # (BE/thư viện) extends tsconfig.json, loại trừ test khi build
```

Trong monorepo, đặt cấu hình base vào `packages/tsconfig/` và `extends` từ mỗi app.
